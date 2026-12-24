# Linux Server Operations Toolkit — Linux Notes

## Day 2: Filesystem, Files, Permissions and Links

**Project:** ACME Cloud — Linux Server Operations Toolkit  
**Environment:** Ubuntu Server 24.04 LTS

---

## 1. Filesystem navigation

Linux uses a hierarchical filesystem structure beginning at `/` (root).

Useful commands:

| Command | Purpose |
|---|---|
| `pwd` | Display current directory |
| `ls` | List directory contents |
| `ls -l` | Display detailed file information |
| `ls -a` | Include hidden files |
| `cd` | Change directory |
| `mkdir -p` | Create nested directories |
| `touch` | Create an empty file or update timestamps |

## 2. File discovery with find

Basic structure:

```bash
find <path> <conditions> <action>
```

Examples:

```bash
find ~/incident-lab/app/ -type f
find ~/incident-lab/app/ -type d
find ~/incident-lab/app/ -type f -name "*.log"
find ~/incident-lab/app/ -type f -iname "*.CONF"
find ~/incident-lab/app/ -type f -size +10M
```

Important options:

- `-type f`: regular files.
- `-type d`: directories.
- `-type l`: symbolic links.
- `-name`: case-sensitive filename matching.
- `-iname`: case-insensitive filename matching.
- `-size`: filter by file size.
- `-mtime`: filter by modification time.

### Using -exec

Execute a command on matching files:

```bash
find ~/incident-lab/app/ -type f -name "*.log" -exec file {} \;
```

- `{}` represents the matching pathname.
- `\;` runs the command separately for each match.
- `+` batches matching pathnames into fewer command invocations.

Example:

```bash
find ~/incident-lab/app/ -type f -name "*.log" -exec ls -lh {} +
```

## 3. File identification and metadata

### file

Identifies the actual file type rather than trusting its extension.

```bash
file ~/incident-lab/app/backups/backup.tar.gz
```

Our lab file had a `.tar.gz` extension but contained ASCII text.

### stat

Displays filesystem metadata.

```bash
stat ~/incident-lab/app/config/application.conf
```

Important fields:

- Inode: filesystem object identifier.
- Links: number of hard links.
- Size: file size in bytes.
- Access: permissions and file type.
- Uid/Gid: owner and group IDs.
- Access time (atime): last access.
- Modify time (mtime): last content modification.
- Change time (ctime): last inode status change.
- Birth: creation time, when supported.

Changing permissions with `chmod` updates ctime but does not necessarily change mtime.

## 4. Linux permissions

Linux has three permission classes:

| Class | Symbol | Meaning |
|---|---|---|
| Owner/User | `u` | File owner |
| Group | `g` | Assigned group |
| Others | `o` | Everyone else |

Three basic permissions:

| Permission | Symbol | Meaning |
|---|---|---|
| Read | `r` | Read file contents |
| Write | `w` | Modify file contents |
| Execute | `x` | Execute a file |

For directories:

- `r`: list directory entries.
- `w`: create, delete or rename entries (normally alongside execute permission).
- `x`: traverse/search the directory.

Useful commands:

```bash
ls -l
stat application.conf
chmod 640 application.conf
```

### Permission auditing with find

```bash
find ~/incident-lab/app/ -type f -perm -002 -ls
```

Find files with others-write permission.

```bash
find ~/incident-lab/app/ -type f -perm -020 -ls
```

Find files with group-write permission.

```bash
find ~/incident-lab/app/ -type f -perm /111 -ls
```

Find files with at least one execute permission bit set.

Important distinction:

- `-perm /MODE`: at least one specified permission bit must match.
- `-perm -MODE`: all specified permission bits must match.

Examples:

| Expression | Meaning |
|---|---|
| `/222` | Any owner, group or others write bit |
| `-222` | All three write bits |
| `/111` | Any execute bit |
| `-111` | All three execute bits |
| `-002` | Others-write bit |

Our `insecure.conf` exercise demonstrated that `-perm /222` matched all five files because every file had owner-write permission.

`-perm /000` is a special GNU find edge case. It matches all files and produces a warning; it is not useful for normal permission auditing.

## 5. Inodes

An inode is a filesystem data structure that stores metadata about a file and references to its data blocks.

It includes:

- Permissions.
- Ownership.
- File size.
- Timestamps.
- Hard-link count.
- Data block references.

The filename is stored in a directory entry, which refers to the inode.

Useful commands:

```bash
ls -li
stat application.conf
```

`ls -i` displays the inode number.

We observed that the inode number shown by `ls -li` matched the `Inode` field from `stat`.

## 6. Hard links

A hard link is another directory entry pointing to the same inode.

Create one:

```bash
ln application.conf application-copy.conf
```

Inspect:

```bash
ls -li
stat application.conf
```

Our experiment showed:

- Both filenames shared the same inode.
- The hard-link count increased from 1 to 2.
- Editing through either filename changed the same underlying file.
- Removing one filename decreased the link count to 1.
- The remaining filename continued to access the file.

Important: Removing one hard link does not necessarily delete the underlying file data.

## 7. Symbolic links

A symbolic link (symlink) is a separate filesystem object that stores the pathname of its target.

Create one:

```bash
ln -s application-copy.conf application-current.conf
```

Inspect:

```bash
ls -li
ls -l
stat application-current.conf
readlink application-current.conf
```

Unlike a hard link:

- A symlink has its own inode.
- It stores a target path.
- Its inode is different from the target's inode.
- It can point to files or directories.
- It can point across filesystems.

### Dangling symbolic links

We renamed the target:

```bash
mv application-copy.conf application-renamed.conf
```

The original symlink still pointed to `application-copy.conf`.

Trying to read it:

```bash
cat application-current.conf
```

returned:

```text
No such file or directory
```

The original file still existed under its new name, but the symlink had become dangling.

## 8. ACME Cloud operational relevance

Understanding filesystem links matters in application deployments.

A deployment might use:

```text
/opt/acme/
├── releases/
│   ├── v1.0/
│   ├── v1.1/
│   └── v1.2/
└── current -> releases/v1.2/
```

The `current` symbolic link identifies the active release.

Operations engineers need to understand how these links behave when releases are renamed, removed or replaced.

---

## Day 2 completion summary

We practised:

- Filesystem navigation.
- File discovery and filtering.
- File identification.
- Metadata inspection.
- File and directory permissions.
- Permission auditing.
- Inodes and hard links.
- Symbolic links and dangling links.

**Next milestone: Day 3 — Processes and Disk Management.**
