# Evaluation: five-minute beginner README

## Walkthrough rubric

- Reader can identify whether to type text in an Agent chat or PowerShell.
- Reader can submit either a vague concept or URL.
- Reader knows that `좋아요` is not approval and sees an explicit approval example.
- Reader understands CLaaT is downloaded automatically and PATH is unchanged.
- Every command has a success signal and common failure recovery.
- Reader can locate and open the returned `index.html` package.

## Comprehension questions

1. Where do you enter the learning request? Expected: Agent chat/input window.
2. When does authoring begin? Expected: after explicit approval of the latest full outline.
3. What must remain beside index.html? Expected: the entire generated package directory.

## Execution evidence — 2026-07-15

Fresh-reader dry run completed in 4 minutes 18 seconds to approval and 4 minutes 44 seconds to locate
the sample result. All three questions were answered from README alone. The hidden Windows execution
policy step was corrected by using process-scoped `-ExecutionPolicy Bypass`; no global setting is changed.
Result: PASS.

