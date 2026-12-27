/**
 * Optional Google Apps Script helper: archive old files inside Google Drive Outbox.
 *
 * Why this exists:
 * - Plan 3 keeps the GCP Service Account strictly `drive.readonly`, so GitHub Actions
 *   cannot move or delete synced files in `GitHub_Outbox/<repo>/`.
 * - Paste this into https://script.google.com/ (running under your own Google account)
 *   and set a weekly time-driven trigger to move files older than DAYS_TO_KEEP into
 *   `GitHub_Outbox_Archive/<repo>/` (moves files; never deletes permanently).
 */

const OUTBOX_ROOT_NAME = 'GitHub_Outbox';
const ARCHIVE_ROOT_NAME = 'GitHub_Outbox_Archive';
const DAYS_TO_KEEP = 14;
const DRY_RUN = true; // Set to false after verifying the log output once.

function archiveOldOutboxFiles() {
  const outboxRoots = DriveApp.getFoldersByName(OUTBOX_ROOT_NAME);
  if (!outboxRoots.hasNext()) {
    Logger.log('Outbox folder not found: ' + OUTBOX_ROOT_NAME);
    return;
  }
  const outboxRoot = outboxRoots.next();
  const archiveRoots = DriveApp.getFoldersByName(ARCHIVE_ROOT_NAME);
  const archiveRoot = archiveRoots.hasNext()
    ? archiveRoots.next()
    : DriveApp.createFolder(ARCHIVE_ROOT_NAME);

  const cutoffMs = Date.now() - DAYS_TO_KEEP * 24 * 60 * 60 * 1000;
  let moved = 0;

  const repoFolders = outboxRoot.getFolders();
  while (repoFolders.hasNext()) {
    const repoFolder = repoFolders.next();
    const repoName = repoFolder.getName();
    const targetFolders = archiveRoot.getFoldersByName(repoName);
    const targetFolder = DRY_RUN
      ? null
      : (targetFolders.hasNext() ? targetFolders.next() : archiveRoot.createFolder(repoName));

    moved += archiveRecursive_(repoFolder, targetFolder, cutoffMs, repoName);
  }

  Logger.log((DRY_RUN ? '[DRY_RUN] Would move ' : 'Moved ') + moved + ' file(s) older than ' + DAYS_TO_KEEP + ' days.');
}

function archiveRecursive_(srcFolder, dstFolder, cutoffMs, relPrefix) {
  let count = 0;
  const files = srcFolder.getFiles();
  while (files.hasNext()) {
    const file = files.next();
    if (file.getLastUpdated().getTime() < cutoffMs) {
      Logger.log((DRY_RUN ? '[DRY_RUN] ' : '[MOVE] ') + relPrefix + '/' + file.getName());
      if (!DRY_RUN) {
        file.moveTo(dstFolder);
      }
      count++;
    }
  }
  const subFolders = srcFolder.getFolders();
  while (subFolders.hasNext()) {
    const sub = subFolders.next();
    const subName = sub.getName();
    let dstSub = null;
    if (!DRY_RUN) {
      const existing = dstFolder.getFoldersByName(subName);
      dstSub = existing.hasNext() ? existing.next() : dstFolder.createFolder(subName);
    }
    count += archiveRecursive_(sub, dstSub, cutoffMs, relPrefix + '/' + subName);
  }
  return count;
}
