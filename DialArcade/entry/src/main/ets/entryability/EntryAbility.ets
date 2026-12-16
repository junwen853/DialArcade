import { UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

export default class EntryAbility extends UIAbility {
  async onWindowStageCreate(stage: window.WindowStage): Promise<void> {
    try {
      const win = await stage.getMainWindow();
      await win.setWindowLayoutFullScreen(true);
      await win.setWindowSystemBarEnable([]);
    } catch {
      hilog.info(0x1, 'DialArcade', 'Using the system window layout');
    }
    try {
      await stage.loadContent('pages/Index');
    } catch (error) {
      hilog.error(0x1, 'DialArcade', 'Opening the arcade failed: %{public}s', String(error));
    }
  }

  onForeground(): void {
    AppStorage.setOrCreate('dialForeground', true);
  }
  onBackground(): void {
    AppStorage.setOrCreate('dialForeground', false);
  }
}
