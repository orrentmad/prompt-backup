# prompt-backup

Prompt Backup writes timestamped snapshots of prompt directories. Each run
creates a UTC-stamped folder holding one tarball per configured source, then
applies age and count retention so the backup root stays bounded.

The entry point is `bin/prompt-backup`; configuration is flat YAML parsed by a
small shell reader, so nothing beyond bash, tar and coreutils is required.

## Quick start

git clone https://github.com/orrentmad/prompt-backup.git
cd prompt-backup
./bin/prompt-backup --config config/prompt-backup.yml

A dry run prints the planned archives without touching the backup root:

./bin/prompt-backup --config config/prompt-backup.yml --dry-run

## Options

| Flag | Argument | Description |
| --- | --- | --- |
| `-c`, `--config` | file | Configuration file, defaults to `config/prompt-backup.yml` |
| `-n`, `--dry-run` | none | Print planned archives and skip writes |
| `-l`, `--list` | none | List existing archive folders and exit |
| `-h`, `--help` | none | Print the usage text |
| `-V`, `--version` | none | Print the version string |

## Configuration keys

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `backup_root` | path | `~/.local/share/prompt-backup` | Destination for stamped folders |
| `retention_days` | integer | `30` | Remove folders older than this many days |
| `retention_count` | integer | `14` | Keep at most this many folders |
| `sources` | list | empty | Directories to archive, `~` is expanded |

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Backup, listing or help completed |
| `1` | Runtime failure such as an unwritable backup root |
| `2` | Usage error, missing config file or unknown flag |

## Sample output

$ ./bin/prompt-backup --config config/prompt-backup.yml
pruned by count: 20240301T051500Z
archived 2 source(s) into /home/runner/.local/share/prompt-backup/20240412T090001Z

## Tests

./tests/run-tests.sh

The harness exercises the YAML reader and both retention strategies against
temporary directories, then removes them on exit.
