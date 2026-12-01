# EYCDTK-1856: Duplicate Assessment Attempts

## Summary

Concurrent requests can create more than one incomplete assessment for a module.
This fix makes duplicate attempts harmless: answers and grading are kept with the
attempt that contains the answers, and stray empty attempts are not reused.

## Support Procedure

Do not delete assessment or response records to repair a stuck test.

1. Ask the user to open the end-of-module assessment results page for the affected module.
2. The results page self-heals a fully answered, ungraded attempt.
3. If the test result is now visible, confirm that the failed-result retake link is available.
4. If only a partial attempt exists, do not grade or delete it. Ask the user to continue the test.
5. If the issue remains, capture the user's ID, module name, assessment IDs and response IDs.
6. Search Splunk for `Duplicate incomplete assessments` and the same user/module identifiers.

## Duplicate Warning

At grading time, the application logs and reports to Sentry a warning containing:

- `user_id`
- module name
- graded assessment ID
- other incomplete assessment IDs

The warning is also exported through the application log telemetry used by Splunk.

## Validation

Run locally:

```sh
bin/docker-rspec spec/models/user_spec.rb spec/services/assessment_progress_spec.rb spec/requests/training_content_spec.rb
```

## Related Behaviour

- Grading an attempt is idempotent.
- A passed attempt is preferred over stray incomplete attempts.
- An incomplete attempt with the most answers is used while the test is in progress.
- Empty attempts started after the latest graded attempt can be used for a new attempt.
- Older empty attempts are ignored.
