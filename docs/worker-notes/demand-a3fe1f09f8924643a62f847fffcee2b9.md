Implement the C archive release workflow within the authorized file set.
Read the plan, gate, C API contract, and existing workflow patterns first.
Add failing Rust checks before the workflow and documentation changes.
Run focused checks and the project gate without publishing or using network builds.
The header uses the existing outdoorsound spelling; archives will retain it and include the requested alias. Added regression checks first; corrected a test delimiter before confirming the missing-workflow failure.
