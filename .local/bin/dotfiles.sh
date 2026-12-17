#!/usr/bin/env bash

# so a failing tar in `tar | gpg` fails the whole pipeline
set -o pipefail

BACKUP_UUID="EAEC-32A3"
BACKUP_MNT="$HOME/mnt/Ventoy"
BACKUP_DIR="$BACKUP_MNT/BACKUP"

# Password for the encrypted private archive. It is itself in PRIVATE, which
# is fine since reading it needs the password; never add it to the git repo.
PASSFILE="$HOME/Documents/dotfiles-pass"
# Google Drive folder that gets a copy of the encrypted private archive
REMOTE="gdrive:BACKUP"

# Private files and directories, relative to $HOME
PRIVATE=(
	"Documents/.linux"
	"Documents/personal"
	"Documents/dotfiles-pass"
	".ssh"
	".config/wireguard/proton.conf"
	".config/gh/hosts.yml"
	".config/rclone/rclone.conf"
	".local/share/zsh/.zsh_history"
	".local/share/zsh/.directory_history"
	".local/share/zoxide"
	".local/share/clipvault.db"
	".config/vivaldi-snapshot/First Run"
	".config/vivaldi-snapshot/Local State"
	".config/vivaldi-snapshot/NativeMessagingHosts"
	".config/vivaldi-snapshot/Default/AdBlockState"
	".config/vivaldi-snapshot/Default/Bookmarks"
	".config/vivaldi-snapshot/Default/ClientCertificates"
	".config/vivaldi-snapshot/Default/Cookies"
	".config/vivaldi-snapshot/Default/DNR Extension Rules"
	".config/vivaldi-snapshot/Default/EncryptedBookmarks2"
	".config/vivaldi-snapshot/Default/Extension Cookies"
	".config/vivaldi-snapshot/Default/Extension Rules"
	".config/vivaldi-snapshot/Default/Extensions"
	".config/vivaldi-snapshot/Default/Extension Scripts"
	".config/vivaldi-snapshot/Default/Extension State"
	".config/vivaldi-snapshot/Default/Favicons"
	".config/vivaldi-snapshot/Default/File System"
	".config/vivaldi-snapshot/Default/GCM Store"
	".config/vivaldi-snapshot/Default/History"
	".config/vivaldi-snapshot/Default/IndexedDB"
	".config/vivaldi-snapshot/Default/Local App Settings"
	".config/vivaldi-snapshot/Default/Local Extension Settings"
	".config/vivaldi-snapshot/Default/Local Storage"
	".config/vivaldi-snapshot/Default/Login Data"
	".config/vivaldi-snapshot/Default/Network Action Predictor"
	".config/vivaldi-snapshot/Default/Preferences"
	".config/vivaldi-snapshot/Default/PreferredApps"
	".config/vivaldi-snapshot/Default/Secure Preferences"
	".config/vivaldi-snapshot/Default/ServerCertificate"
	".config/vivaldi-snapshot/Default/Service Worker/Database"
	".config/vivaldi-snapshot/Default/Sessions"
	".config/vivaldi-snapshot/Default/Sessions_Encrypted"
	".config/vivaldi-snapshot/Default/Session Storage"
	".config/vivaldi-snapshot/Default/Shortcuts"
	".config/vivaldi-snapshot/Default/Storage"
	".config/vivaldi-snapshot/Default/Sync App Settings"
	".config/vivaldi-snapshot/Default/Sync Data"
	".config/vivaldi-snapshot/Default/Sync Extension Settings"
	".config/vivaldi-snapshot/Default/Top Sites"
	".config/vivaldi-snapshot/Default/Web Applications"
	".config/vivaldi-snapshot/Default/Web Data"
	".config/vivaldi-snapshot/Default/WebStorage"
)

push() {
	# -g: git only, -p: private archives only, no flag: both
	local do_git=1 do_private=1
	case "$1" in
	"") ;;
	-g) do_private=0 ;;
	-p) do_git=0 ;;
	*) usage; exit 2 ;;
	esac

	# Vivaldi's databases must not be copied while it writes to them; checked
	# first so nothing is pushed or archived when it is running
	if [ $do_private = 1 ] && pgrep -f '/opt/vivaldi-snapshot/vivaldi-bin' >/dev/null; then
		printf "dotfiles: Vivaldi Snapshot is running, close it first\n" >&2
		exit 1
	fi

	if [ $do_git = 1 ]; then
		git --git-dir="$HOME/.dotfiles-git" --work-tree="$HOME" add -u
		git --git-dir="$HOME/.dotfiles-git" --work-tree="$HOME" commit -m "update"
		git --git-dir="$HOME/.dotfiles-git" --work-tree="$HOME" push
	fi

	local private=() p
	if [ $do_private = 1 ]; then
		for p in "${PRIVATE[@]}"; do
			if [ -e "$HOME/$p" ]; then
				private+=("$p")
			else
				printf "dotfiles: not found, skipped: %s\n" "$p" >&2
			fi
		done
	fi

	# without the drive mounted, cp would silently write into the empty
	# mountpoint directory on the home disk instead
	# checks that it is this exact partition mounted there, not just anything
	mkdir -p "$BACKUP_MNT"
	findmnt -S UUID="$BACKUP_UUID" -M "$BACKUP_MNT" >/dev/null ||
		sudo mount -o uid="$(id -u)",gid="$(id -g)" UUID="$BACKUP_UUID" "$BACKUP_MNT"
	if ! findmnt -S UUID="$BACKUP_UUID" -M "$BACKUP_MNT" >/dev/null; then
		printf "dotfiles: backup drive (UUID %s) is not mounted at %s, backup not written\n" "$BACKUP_UUID" "$BACKUP_MNT" >&2
		exit 1
	fi

	# -C "$HOME" stores paths relative to home, so extracting from ~ on a
	# new system puts everything back in the same place.
	# Each archive is written to a .tmp file first and renamed only once it
	# succeeds, so a failed run never destroys the previous backup.
	# Restore with: gpg -d dotfiles-private.tar.gz.gpg | tar -C ~ -xzf -
	local written=0 uploaded=0
	mkdir -p "$BACKUP_DIR" || written=1

	if [ $do_private = 1 ] && [ $written -eq 0 ]; then
		tar -C "$HOME" -czf - "${private[@]}" |
			gpg --batch --yes --pinentry-mode loopback --passphrase-file "$PASSFILE" \
				--symmetric --cipher-algo AES256 -o "$BACKUP_DIR/dotfiles-private.tar.gz.gpg.tmp" &&
			mv "$BACKUP_DIR/dotfiles-private.tar.gz.gpg.tmp" "$BACKUP_DIR/dotfiles-private.tar.gz.gpg" ||
			written=1
	fi

	if [ $do_git = 1 ] && [ $written -eq 0 ]; then
		tar -C "$HOME" -czf "$BACKUP_DIR/dotfiles-git.tar.gz.tmp" .dotfiles-git &&
			mv "$BACKUP_DIR/dotfiles-git.tar.gz.tmp" "$BACKUP_DIR/dotfiles-git.tar.gz" ||
			written=1
	fi

	sync || written=1

	# Drive keeps the previous copy until the upload completes, then replaces it
	if [ $do_private = 1 ] && [ $written -eq 0 ]; then
		rclone copyto "$BACKUP_DIR/dotfiles-private.tar.gz.gpg" "$REMOTE/dotfiles-private.tar.gz.gpg" ||
			uploaded=1
	fi

	rm -f "$BACKUP_DIR"/*.tmp
	sudo umount "$BACKUP_MNT"

	if [ $written -ne 0 ]; then
		printf "dotfiles: failed to write backups to %s, nothing uploaded\n" "$BACKUP_DIR" >&2
		exit 1
	fi
	if [ $uploaded -ne 0 ]; then
		printf "dotfiles: backups written to the drive, but upload to %s failed\n" "$REMOTE" >&2
		exit 1
	fi
}

usage() {
	printf "usage: %s push [-g | -p]\n" "$(basename "$0")" >&2
	printf "  -g  git only: add, commit and push the dotfiles repo, and write an\n" >&2
	printf "      archive of it to the backup drive\n" >&2
	printf "  -p  private only: write the encrypted private archive to the backup\n" >&2
	printf "      drive and upload it to Google Drive\n" >&2
}

case "$1" in
push) push "$2" ;;
*) usage ;;
esac
