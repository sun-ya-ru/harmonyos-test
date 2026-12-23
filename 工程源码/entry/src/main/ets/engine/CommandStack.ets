/**
 * 命令接口与撤销/重做栈。
 * 栈只依赖 Command 抽象，不依赖 UI 或持久化，因此可以直接在单测里验证。
 */
export interface Command {
  label: string;
  execute(): void;
  undo(): void;
}

export class CommandStack {
  private limit: number;
  private undoStack: Command[];
  private redoStack: Command[];

  constructor(limit: number) {
    this.limit = limit > 0 ? limit : 30;
    this.undoStack = [];
    this.redoStack = [];
  }

  /** 执行命令并压入撤销栈；超过上限时丢弃最早的一条。 */
  push(command: Command): void {
    command.execute();
    this.undoStack.push(command);
    while (this.undoStack.length > this.limit) {
      this.undoStack.shift();
    }
    this.redoStack = [];
  }

  undo(): boolean {
    const command: Command | undefined = this.undoStack.pop();
    if (command === undefined) {
      return false;
    }
    command.undo();
    this.redoStack.push(command);
    return true;
  }

  redo(): boolean {
    const command: Command | undefined = this.redoStack.pop();
    if (command === undefined) {
      return false;
    }
    command.execute();
    this.undoStack.push(command);
    return true;
  }

  canUndo(): boolean {
    return this.undoStack.length > 0;
  }

  canRedo(): boolean {
    return this.redoStack.length > 0;
  }

  undoCount(): number {
    return this.undoStack.length;
  }

  redoCount(): number {
    return this.redoStack.length;
  }

  undoLabel(): string {
    if (this.undoStack.length === 0) {
      return '';
    }
    return this.undoStack[this.undoStack.length - 1].label;
  }

  redoLabel(): string {
    if (this.redoStack.length === 0) {
      return '';
    }
    return this.redoStack[this.redoStack.length - 1].label;
  }

  clear(): void {
    this.undoStack = [];
    this.redoStack = [];
  }
}
