# Développement distant sur une VM (sshfs + LSP)

Éditer les fichiers d'une VM (libvirt ou autre) depuis le Neovim de l'hôte, avec le `clangd` **de la VM**.
Les chemins d'include absolus de `compile_commands.json` restent donc valides.

Configuration : [`lua/plugins/remote.lua`](../lua/plugins/remote.lua), wrapper : [`scripts/remote-lsp-proxy.py`](../scripts/remote-lsp-proxy.py).

## Fonctionnement

| Brique | Rôle |
|--------|------|
| `remote-sshfs.nvim` | monte tout le système de fichiers de la VM (`/`) dans `~/.sshfs/` |
| `remote-lsp.nvim` | lance le serveur LSP dans la VM via ssh |
| `remote-lsp-proxy.py` | traduit les chemins `<montage>/x` ↔ `/x` |

Toute la VM étant montée, chaque chemin renvoyé par `clangd` (projet, `/usr/include`, en-têtes noyau) est un fichier ouvrable : `gd` fonctionne.

## Prérequis

**Hôte** : `ssh`, `sshfs`, `python3`.

**VM** : un serveur SSH avec SFTP, `clangd`, et `find` / `grep`.

## Mise en place

1. Trouver l'adresse de la VM (réseau libvirt `default`) :

   ```bash
   virsh net-dhcp-leases default
   ```

2. Installer une clé SSH (le serveur LSP se lance sans saisie de mot de passe) :

   ```bash
   ssh-copy-id dev@192.168.122.87
   ```

3. Déclarer l'hôte dans `~/.ssh/config` :

   ```sshconfig
   Host vmdev 192.168.122.87
       HostName 192.168.122.87
       User dev
   # Path=/
   # Project=/home/dev/project
   ```

   - `# Path=/` : dossier distant à monter. Garder `/`, sans quoi seul `/home/<User>` est monté.
   - `# Project=` : dossier dans lequel Neovim se place après la connexion.

4. Générer `compile_commands.json` dans la VM, à la racine du projet ou dans `build/` :

   ```bash
   cmake -S . -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON   # projet CMake
   bear -- make                                             # projet Makefile
   ```

## Utilisation

| Raccourci | Action |
|-----------|--------|
| `<Space>Rc` | se connecter (choix de l'hôte) et aller dans le projet |
| `<Space>Rd` | arrêter les clients LSP distants puis démonter |
| `<Space>Re` | éditer la configuration SSH |
| `<Space>Rf` | chercher un fichier (`find` exécuté sur la VM) |
| `<Space>Rg` | chercher dans les fichiers (`grep` exécuté sur la VM) |
| `<Space>Ri` | état de la connexion et commande LSP utilisée |
| `<Space>Rl` | suivre le journal du proxy LSP |

## Personnalisation

Dans la table `remote_servers` de `remote.lua` :

- déplacer d'autres serveurs sur la VM (`rust_analyzer`, `pylsp`) ;
- `--compile-commands-dir=...` si `compile_commands.json` est ailleurs ;
- `--query-driver=...` pour un compilateur croisé.

## Dépannage

- `<Space>Ri` indique si le client attaché est `remote-clangd`.
- `<Space>Rl` affiche le journal, stocké dans `~/.cache/nvim/remote_lsp_logs` (purgé après 3 jours).
- Montage resté actif après un plantage : `fusermount -u ~/.sshfs/<hôte>`.
