import {Schema} from 'effect';
import {CliError} from 'effect/cli';

const describe = (cause: unknown) => (cause instanceof Error ? cause.message : String(cause));

export class ConfigFileLoadError extends Schema.TaggedError<ConfigFileLoadError>()(
  'ConfigFileLoadError',
  {path: Schema.String, cause: Schema.Defect()},
) {
  override get [CliError.userMessage]() {
    return `Could not load config file ${this.path}: ${describe(this.cause)}`;
  }
}

export class FeatureBuildError extends Schema.TaggedError<FeatureBuildError>()(
  'FeatureBuildError',
  {market: Schema.String, feature: Schema.String, cause: Schema.Defect()},
) {
  override get [CliError.userMessage]() {
    return `${this.feature} failed to build on ${this.market}: ${describe(this.cause)}`;
  }
}

export class FormatError extends Schema.TaggedError<FormatError>()('FormatError', {
  filepath: Schema.String,
  cause: Schema.Defect(),
}) {
  override get [CliError.userMessage]() {
    return `prettier could not format the generated ${this.filepath}: ${describe(this.cause)}`;
  }
}

export class TemplateError extends Schema.TaggedError<TemplateError>()('TemplateError', {
  template: Schema.String,
  cause: Schema.Defect(),
}) {
  override get [CliError.userMessage]() {
    return `Rendering ${this.template} failed: ${describe(this.cause)}`;
  }
}
