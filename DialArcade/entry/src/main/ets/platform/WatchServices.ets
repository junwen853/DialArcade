import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { media } from '@kit.MediaKit';
import { audio } from '@kit.AudioKit';
import { WatchHaptics } from './WatchHaptics';
import { TouchPulse } from '../game/Feedback';
import { Arcade, LIBRARY, Records } from '../game/Arcade';
import { Cue } from '../game/Game';

const CLIPS: string[] = ['', 'laser', 'rifle', 'tap', 'hit', 'flip', 'pocket', 'miss', 'win'];
export class WatchServices {
  private host: common.UIAbilityContext;
  private pref?: preferences.Preferences;
  private pool?: media.SoundPool;
  private sounds: number[] = [];
  private openFiles: string[] = [];
  private dead: boolean = false;
  private lastSound: number = 0;
  private haptics: WatchHaptics = new WatchHaptics();
  private vibrationOn: boolean = true;
  constructor(host: common.UIAbilityContext) {
    this.host = host;
  }
  open(a: Arcade): void {
    try {
      this.pref = preferences.getPreferencesSync(this.host, { name: 'dial_arcade_v1' });
      const p = this.pref;
      const choice = p.getSync('choice', 0);
      const seen = p.getSync('seen', 0);
      if (
        typeof choice === 'number' &&
        Number.isInteger(choice) &&
        choice >= 0 &&
        choice < LIBRARY.length
      ) {
        a.data.selected = choice;
      }
      if (typeof seen === 'number') {
        a.data.seen = seen & ((1 << LIBRARY.length) - 1);
      }
      a.data.sound = p.getSync('sound', true) === true;
      a.data.haptics = p.getSync('vibration', true) === true;
      const level = p.getSync('hapticLevel', 1);
      if (typeof level === 'number' && Number.isInteger(level) && level >= 0 && level <= 2) { a.data.hapticLevel = level; }
      for (let i = 0; i < LIBRARY.length; i++) {
        const value = p.getSync('best' + i, 0);
        if (typeof value === 'number' && Number.isFinite(value) && value > 0) {
          a.data.best[i] = value;
        }
      }
    } catch {
      /* Storage can be unavailable in the development preview. */
    }
    a.save = () => {
      this.persist(a.data);
    };
    if (canIUse('SystemCapability.Multimedia.Media.SoundPool')) {
      this.loadSounds();
    }
  }
  private persist(r: Records): void {
    const p = this.pref;
    if (!p) {
      return;
    }
    try {
      p.putSync('choice', r.selected);
      p.putSync('seen', r.seen);
      p.putSync('sound', r.sound);
      p.putSync('vibration', r.haptics);
      p.putSync('hapticLevel', r.hapticLevel);
      for (let i = 0; i < r.best.length; i++) {
        p.putSync('best' + i, r.best[i]);
      }
      p.flush().catch(() => {});
    } catch {}
  }
  private async loadSounds(): Promise<void> {
    try {
      const pool = await media.createSoundPool(3, {
        usage: audio.StreamUsage.STREAM_USAGE_GAME,
        rendererFlags: 0
      });
      if (this.dead) {
        await pool.release();
        return;
      }
      this.pool = pool;
      for (let i = 1; i < CLIPS.length && !this.dead; i++) {
        const name = 'sfx/' + CLIPS[i] + '.wav';
        try {
          const fd = await this.host.resourceManager.getRawFd(name);
          if (this.dead) {
            await this.host.resourceManager.closeRawFd(name);
            return;
          }
          this.openFiles.push(name);
          this.sounds[i] = await pool.load(fd.fd, fd.offset, fd.length);
        } catch {}
      }
    } catch {}
  }
  silence(): void { this.haptics.stop(); }
  emit(pulse: TouchPulse, cue: Cue, r: Records): void {
    if (this.dead) { return; }
    if (r.haptics) { this.haptics.play(pulse, r.hapticLevel); }
    else if (this.vibrationOn) { this.haptics.stop(); }
    this.vibrationOn = r.haptics;
    if (cue === Cue.Quiet) {
      return;
    }
    const now = Date.now();
    if (
      r.sound &&
      this.pool &&
      this.sounds[cue] > 0 &&
      (now - this.lastSound >= 50 || cue >= Cue.Pocket)
    ) {
      this.lastSound = now;
      const volume = cue === Cue.Rifle ? 0.32 : cue === Cue.Laser ? 0.19 : 0.49;
      this.pool
        .play(this.sounds[cue], { leftVolume: volume, rightVolume: volume, priority: cue })
        .catch(() => {});
    }
  }
  close(): void {
    this.dead = true;
    this.silence();
    this.closeSound();
  }
  private async closeSound(): Promise<void> {
    if (this.pool) {
      await this.pool.release().catch(() => {});
      this.pool = undefined;
    }
    for (let i = 0; i < this.openFiles.length; i++) {
      await this.host.resourceManager.closeRawFd(this.openFiles[i]).catch(() => {});
    }
    this.openFiles = [];
  }
}
