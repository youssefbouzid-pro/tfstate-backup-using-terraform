# Collaborative-Terraform-Labs

Challenge bonus Terraform : backend distant S3 + déploiement de ressources AWS.

## Architecture

Le dépôt contient deux configurations racine :

| Dossier | Rôle | State |
|---------|------|-------|
| `bootstrap/` | Crée le bucket S3 qui stockera le state (versioning, chiffrement, blocage public) | Local (une seule fois) |
| `.` (racine) | VPC, subnet public, internet gateway, table de routage, security group et instance EC2 | S3 distant (`use_lockfile`) |

Le backend S3 est défini dans `terraform.tf` :

```hcl
backend "s3" {
  bucket       = "collab-tfstate-339712919314"
  key          = "CIM-J-C/terraform.tfstate"
  region       = "us-east-1"
  encrypt      = true
  use_lockfile = true
}
```

`use_lockfile` (Terraform >= 1.11) active le verrouillage natif S3 via `<key>.tflock`.
Aucune table DynamoDB n'est nécessaire.

## Prérequis

- Terraform >= 1.16 (le binaire 1.16.7 est installé dans `~/.local/bin/terraform`)
- AWS CLI configuré avec des identifiants valides (`aws sts get-caller-identity`)
- Un profil AWS ou les variables d'environnement `AWS_ACCESS_KEY_ID`,
  `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`

> Les identifiants AWS Academy / Learner Lab expirent régulièrement. Rafraîchissez-les
> avant chaque session, sinon `terraform plan` échoue avec `InvalidClientTokenId`.

## Déploiement (par membre)

1. **Créer le bucket de state** (une seule fois par groupe) :

   ```bash
   ./bootstrap/create_state_bucket.sh
   ```

   Le script est idempotent : il crée le bucket s'il n'existe pas, puis active le
   versioning, le chiffrement AES256, le blocage de l'accès public et
   `BucketOwnerEnforced`. Pour utiliser un autre nom de bucket, passez-le en premier
   argument puis reportez la même valeur dans `terraform.tf` :

   ```bash
   ./bootstrap/create_state_bucket.sh mon-bucket-unique eu-west-3
   ```

   > Pourquoi un script et pas Terraform ? Le compte AWS Academy utilisé ici applique
   > une SCP qui refuse `s3:GetBucketObjectLockConfiguration`. Le provider AWS lit
   > cette configuration à chaque refresh de `aws_s3_bucket`, donc le bucket de state
   > ne peut pas être géré par Terraform dans ce lab. Le backend S3, lui, n'appelle
   > jamais cette API et fonctionne normalement.

2. **Initialiser le backend distant** depuis la racine :

   ```bash
   terraform init
   ```

   Si un ancien state local existe et doit être conservé, utilisez
   `terraform init -migrate-state` (demande une confirmation).

3. **Valider et prévisualiser** :

   ```bash
   terraform fmt -recursive
   terraform validate
   terraform plan -out=tfplan
   ```

4. **Appliquer** (après revue du plan) :

   ```bash
   terraform apply tfplan
   ```

5. **Afficher les sorties** :

   ```bash
   terraform output
   ```

6. **Détruire les ressources** (si nécessaire) :

   ```bash
   terraform destroy
   ```

## Tests

Les tests natifs utilisent un provider AWS simulé (`mock_provider`) et ne contactent pas AWS :

```bash
terraform test
```

## Conventions

- Variables typées, documentées et validées (`variables.tf`).
- Tous les outputs sont documentés (`outputs.tf`).
- Tags par défaut appliqués à toutes les ressources via `default_tags`.
- Nommage en `lowercase_snake_case` pour le code, `Name` en tag pour l'affichage.
- Le state, les plans et les providers locaux (`.terraform/`) sont ignorés par Git.
- `.terraform.lock.hcl` est versionné pour verrouiller les versions de provider.

## Hygiène Git

Ne jamais committer :

- `terraform.tfstate`, `*.tfplan`
- le dossier `.terraform/`
- `*.tfvars` contenant des secrets (`terraform.tfvars`)

Retirer un state déjà suivi par Git :

```bash
git rm --cached terraform.tfstate
git rm -r --cached .terraform
```
