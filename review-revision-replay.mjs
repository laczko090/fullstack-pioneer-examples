import assert from 'node:assert/strict';

const revisionA = 'a'.repeat(40);
const revisionB = 'b'.repeat(40);

function planBuild(head, event) {
  if (event.sourceCommit !== head) return null;
  return { sourceVersion: head, idempotencyToken: event.id };
}

function buildReport(requestedCommit, resolvedCommit, buildStatus) {
  return {
    checkedCommit: requestedCommit,
    status: buildStatus === 'SUCCEEDED' && requestedCommit !== resolvedCommit
      ? 'SOURCE_MISMATCH'
      : buildStatus,
  };
}

function hasPassingCheck(head, reports) {
  return reports.some(({ checkedCommit, status }) => checkedCommit === head && status === 'SUCCEEDED');
}

const eventA = { id: 'source-event-a', sourceCommit: revisionA };
const eventB = { id: 'source-event-b', sourceCommit: revisionB };
const requestA = planBuild(revisionA, eventA);

assert.deepEqual(requestA, { sourceVersion: revisionA, idempotencyToken: eventA.id });
assert.deepEqual(planBuild(revisionA, eventA), requestA);
console.log('Duplicate delivery for A: both requests carry the same idempotency token.');

assert.equal(planBuild(revisionB, eventA), null);
assert.equal(planBuild(revisionB, eventB).sourceVersion, revisionB);
console.log('A is superseded by B: the delayed event for A does not request a build.');

const reports = [buildReport(revisionA, revisionA, 'SUCCEEDED')];
assert.equal(hasPassingCheck(revisionA, reports), true);
assert.equal(hasPassingCheck(revisionB, reports), false);
console.log('A finishes after the update: its green result does not count for B.');

reports.push(buildReport(revisionB, revisionA, 'SUCCEEDED'));
assert.equal(reports.at(-1).status, 'SOURCE_MISMATCH');
assert.equal(hasPassingCheck(revisionB, reports), false);
console.log('Build requested B but resolved A: SOURCE_MISMATCH.');

reports.push(buildReport(revisionB, revisionB, 'SUCCEEDED'));
assert.equal(hasPassingCheck(revisionB, reports), true);
console.log('Build requested and resolved B: B now has a passing check.');
