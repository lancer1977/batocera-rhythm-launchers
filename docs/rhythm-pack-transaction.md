# Rhythm pack staged apply and recovery

`rhythm_pack_transaction.py` applies one explicitly selected READY schema-1 plan. It never launches StepMania or ITGmania. Apply requires runtime, profile, source, inventory, trusted validator source, Songs root, and `--game-stopped`. It reruns the live validator and preview before writing and compares the supplied plan with the fresh result, excluding only free-space telemetry. Edited, stale, blocked, report-only, and source-drifted plans are refused.

The destination pack directory must be absent. Existing packs are refused without merging or replacing content. Files are copied into a private staging directory under Songs, checked against preview hashes, then activated by same-filesystem atomic directory rename. Free space is rechecked before staging. Directory traversal uses `O_NOFOLLOW`; symlinks, traversal, and unsupported entries are rejected.

Each transaction writes a versioned receipt in `.rhythm-pack-transactions/`, recording runtime/profile/pack, prior destination state, and exact owned paths, sizes, and SHA-256 values. Stages and receipts survive interruption.

Ownership binds the directory device/inode and nonce **plus** the marker file's
device/inode, byte count, modification time and change time in nanoseconds.
Marker bytes and metadata are read from the same non-following, nonblocking
regular-file descriptor. This rejects a byte-identical copied marker when a
filesystem reuses a deleted pack directory's inode. Legacy receipts lacking
`ownership.markerIdentity`, or receipts with malformed marker metadata, fail
closed without deleting or adopting content; they are not automatically upgraded.
These local filesystem checks are not signatures or a defense against a same-user
actor who can rewrite receipts, and do not establish physical filesystem support.
Do not remove pending stages manually. Recursive chmod/chown, relabeling or other
marker metadata changes (and mounts that change device identity) also fail closed.
The operator must inspect such preserved data manually; the tool does not
silently adopt it or rewrite its ownership stamp. Inspect or finish a transaction with:

```sh
python3 rhythm_pack_transaction.py recover --target "$SONGS_ROOT" --transaction TRANSACTION_ID
```

When recovery needs to activate a staged pack, provide the original live library and trusted validator source so recovery can rerun validation against the receipt's activation snapshot:

```sh
python3 rhythm_pack_transaction.py recover --target "$SONGS_ROOT" \
  --transaction TRANSACTION_ID --source "$LIBRARY_ROOT" \
  --validator-source "$VALIDATOR_SOURCE" --game-stopped
```

Recovery refuses activation if those inputs are missing, the live validator/source has drifted, or the receipt lacks the original activation validation provenance. The staged directory and ownership receipt are preserved for inspection or rollback. Rollback does not require these arguments. Recovery of an already-active transaction verifies the owned content and may refresh its durable receipt; it does not activate new content and remains idempotent.

Activating a staged pack during recovery also requires `--game-stopped`. A rollback that ends in `rollback-conflict` exits 1.

Rollback removes only unchanged transaction-owned files. It preserves modified files and unrelated content, reports conflicts, and removes directories only when empty. Recovery around activation checks the receipt, stage, destination, and exact owned hashes; uncertain destinations are preserved as conflicts. Repeating recovery/rollback is safe.

### Interrupted rollback

If rollback stops partway, run the same `rollback` command again. The receipt
shows `rolling-back` until it finishes, and plain `recover` refuses to activate
or adopt that transaction. After all installed files are removed, the emptied
pack directory is renamed to the transaction's private
`.rhythm-pack-stage-TRANSACTION_ID` name before its marker is deleted, so a rerun
can finish without guessing about a directory at the pack's own name.

The rerun either ends `rolled-back` or preserves what it cannot remove. A
`rollback-conflict` receipt lists each path (relative to Songs) and why under
`remaining`; clear those yourself and run `rollback` again. An ownership failure
exits 1 with an error naming the directories left untouched. A transaction
interrupted by an earlier version of this tool, between removing the marker and
recording the result, has no progress record and still needs manual inspection.
Older versions reject receipts that are in the `rolling-back` state.

Plans must come from `rhythm_pack_preview.py` with `--validator-source` and be stored outside source and target trees. Example:

```sh
python3 rhythm_pack_transaction.py apply \
  --plan /tmp/selected-plan.json --source "$LIBRARY_ROOT" \
  --inventory "$INVENTORY_JSON" --validator-source "$VALIDATOR_SOURCE" \
  --pack 'pack:Group' --runtime stepmania-flatpak \
  --profile stock-stepmania-flatpak --target "$SONGS_ROOT" --apply --game-stopped
```

Automated tests use synthetic temporary roots and fixture-only interruption injection; they do not use a physical device, NAS, mount, or real media. Run `bash tests/test-pack-transaction.sh`, then `bash tests/test-fd-ancestry.sh`, `bash tests/test-versioned-extract.sh`, `bash tests/install-config-preservation.sh`, and `bash tests/test-pack-preview.sh`.

The shell transaction suite uses a synthetic validator stand-in. Qualify the actual
validator separately with a trusted source root:

```sh
RHYTHM_VALIDATOR_SOURCE=/path/to/stepmania-song-validator/src \
  python3 tests/test-real-validator-transaction.py
```

This lane exercises the real validator against synthetic chart/audio-byte inputs,
including both runtime selections, receipt ownership, interrupted recovery,
source/provider refusal and rollback. It fails rather than silently skipping
when the provider source is not supplied. This is not real-library or physical
installation evidence. Plans from before diagnostic findings were included must
be regenerated; removing findings from a plan does not bypass fresh-plan checks.
