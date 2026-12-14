import {Context, Layer} from 'effect';

export class ProjectRoot extends Context.Service<ProjectRoot, string>()('generator/ProjectRoot') {
  static readonly layer = Layer.sync(ProjectRoot, () => process.cwd());
}
