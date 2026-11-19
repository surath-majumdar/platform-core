# ${{ values.name }}

${{ values.description }}

* **Owner:** `${{ values.owner }}`
* **FinOps Cost Center:** `${{ values.costCenter }}`
* **Infra Repo:** `${{ values.githubOwner }}/${{ values.name }}-infra`

## Local Verification
After deploying via the companion infra repository, verify the live endpoint:
```bash
curl http://localhost:30080/api/hello