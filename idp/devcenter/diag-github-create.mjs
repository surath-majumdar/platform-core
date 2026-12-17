// Temporary diagnostic (delete after use).
// Repeats devcenter's "create org repository" call with the same library (octokit)
// and the same parameters as publish:github, but with automatic retries OFF,
// so the FIRST response from GitHub is shown instead of the retry's "already exists".
//
// Usage (from idp/devcenter, with GITHUB_TOKEN exported):
//   node diag-github-create.mjs
import { Octokit } from "octokit";

const org = "smtech-io";
const name = `diag-create-${Date.now()}`;
const octokit = new Octokit({ auth: process.env.GITHUB_TOKEN, retry: { enabled: false }, throttle: { enabled: false } });

const t0 = Date.now();
try {
  const res = await octokit.rest.repos.createInOrg({
    org, name,
    private: true, visibility: "private",
    description: "devcenter diagnostic",
    allow_auto_merge: false, allow_merge_commit: true, allow_rebase_merge: true,
    allow_squash_merge: true, allow_update_branch: false, delete_branch_on_merge: false,
  });
  console.log(`OK ${res.status} in ${Date.now() - t0} ms: ${res.data.full_name}`);
} catch (e) {
  console.log(`FAILED after ${Date.now() - t0} ms`);
  console.log("status:", e.status, "| code:", e.code ?? e.cause?.code);
  console.log("message:", e.message);
  console.log("request id:", e.response?.headers?.["x-github-request-id"]);
}
// Show whether GitHub created the repo anyway, then clean up.
try {
  const r = await octokit.rest.repos.get({ owner: org, repo: name });
  console.log(`Repo exists afterwards: yes (created ${r.data.created_at}). Deleting it.`);
  await octokit.rest.repos.delete({ owner: org, repo: name });
} catch { console.log("Repo exists afterwards: no"); }
