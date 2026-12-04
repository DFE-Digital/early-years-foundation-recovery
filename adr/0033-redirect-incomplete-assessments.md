# Redirect Incomplete Assessments To The First Unanswered Question

* Status: accepted

## Context and Problem Statement

Assessment grading requires a response to every summative question. When a
response is missing, grading must be skipped so that a partial score is not
persisted as the assessment result.

The final-question submission and the assessment-results page are both
reachable when an earlier response is missing, for example if a save was
delayed or lost. In that case, the user could be sent to the results page even
though grading correctly declined to complete the attempt. The page can show a
score calculated from the partial answers, which may look like a completed
result. It could also record a completion event for an attempt that is still
incomplete.

## Decision Drivers

- Never treat a partial set of answers as a completed assessment.
- Give the user a clear path to complete an attempt with a missing response.
- Preserve existing answers rather than forcing a restart.
- Continue recovering complete attempts whose result has not yet been graded.

## Considered Options

1. Show the results page with a partial score and leave the attempt ungraded.
2. Send the user to the assessment introduction and require a restart.
3. Redirect the user to the first unanswered summative question.

## Decision Outcome

Chosen option: 3.

When a final-question submission or direct results-page request finds an
incomplete assessment, redirect to its first unanswered summative question.
Keep existing answers so the user can fill the gap and continue. Do not grade
or record a completion event until every summative question has a response.

The results page continues to self-heal complete but ungraded attempts by
grading them when it is loaded. This decision changes only the handling of
incomplete attempts.

## Consequences

- Users are returned to the point where their assessment is incomplete instead
  of being shown a potentially misleading partial score.
- Previously saved answers remain available; the attempt can be completed
  without restarting.
- An incomplete attempt remains ungraded until all required responses exist.
- Complete but ungraded attempts continue to be recovered on the results page.
