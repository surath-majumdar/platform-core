import { createBackendModule } from '@backstage/backend-plugin-api';
import {
  createTemplateAction,
  scaffolderActionsExtensionPoint,
} from '@backstage/plugin-scaffolder-node';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import path from 'node:path';

const execFileAsync = promisify(execFile);

export const conftestVerifyAction = createTemplateAction<{
  targetPath: string;
  files: string[];
  policyRepo: string;
}>({
  id: 'governance:conftest:verify',
  description: 'Runs centralized OPA/Rego policies via Conftest before publishing repos',
  schema: {
    input: {
      type: 'object',
      required: ['targetPath', 'files', 'policyRepo'],
      properties: {
        targetPath: {
          type: 'string',
          title: 'Target Path',
          description: 'Subdirectory in the Scaffolder workspace (e.g., ./app)',
        },
        files: {
          type: 'array',
          items: { type: 'string' },
          title: 'Files to Validate',
        },
        policyRepo: {
          type: 'string',
          title: 'Central Policy Repo URL',
        },
      },
    },
  },
  async handler(ctx) {
    const workDir = path.resolve(ctx.workspacePath, ctx.input.targetPath);
    const args = ['test', ...ctx.input.files, '--update', ctx.input.policyRepo];

    ctx.logger.info(`Running Day-0 Governance Gate: conftest ${args.join(' ')}`);

    try {
      const { stdout } = await execFileAsync('conftest', args, { cwd: workDir });
      ctx.logger.info(`Governance Gate PASSED:\n${stdout}`);
    } catch (err: any) {
      const output = err.stdout || err.stderr || err.message;
      ctx.logger.error(`Governance Gate BLOCKED scaffolding:\n${output}`);
      throw new Error(`OPA/Rego Policy Violation:\n${output}`);
    }
  },
});

export default createBackendModule({
  pluginId: 'scaffolder',
  moduleId: 'governance-conftest-action',
  register(env) {
    env.registerInit({
      deps: {
        scaffolder: scaffolderActionsExtensionPoint,
      },
      async init({ scaffolder }) {
        scaffolder.addActions(conftestVerifyAction);
      },
    });
  },
});