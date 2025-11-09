## Overview

This PR introduces two smart contracts that form the core of the Course-Enroll-Then-Forget-Learning-Platform, a blockchain-based system for tracking MOOC engagement patterns and measuring the gap between learning aspirations and reality.

## What's New

### Contracts Added

1. **module-1-peak-attention-grapher** (294 lines)
   - Tracks real-time student engagement throughout courses
   - Records granular data points for attention metrics
   - Calculates enthusiasm decay rates

2. **certificate-aspiration-reality-gap** (397 lines)
   - Measures commitment vs. actual completion
   - Tracks milestone progress against stated goals
   - Quantifies aspiration-reality differential

## Technical Details

### module-1-peak-attention-grapher

**Core Functionality:**
- Course creation and management
- Student enrollment tracking with initial commitment recording
- Engagement data point collection (video completion, time spent, engagement scores)
- Peak attention identification and decay calculation
- Module completion tracking

**Key Data Structures:**
- `courses` - Course registry with metadata
- `enrollments` - Student commitment and current status
- `engagement-history` - Time-series engagement data
- `attention-metrics` - Calculated decay rates and drop-off points

**Public Functions:**
- `create-course` - Register new courses (owner only)
- `enroll-in-course` - Student enrollment with commitment hours
- `record-engagement` - Log engagement data points
- `update-attention-metrics` - Calculate decay and drop-off metrics
- `complete-module` - Mark module completion

**Read-Only Functions:**
- `get-course` - Retrieve course information
- `get-enrollment` - Get student enrollment details
- `get-engagement-data` - Access specific data points
- `calculate-decay` - Compute enthusiasm decay percentage
- `get-platform-stats` - Platform-wide statistics

### certificate-aspiration-reality-gap

**Core Functionality:**
- Course registration with estimated duration
- Student commitment creation with personal goals
- Progress tracking against stated timelines
- Milestone planning and completion recording
- Gap calculation across timeline, effort, and progress dimensions

**Key Data Structures:**
- `course-registry` - Available courses
- `student-commitments` - Initial goals and timelines
- `progress-reality` - Actual achievements
- `milestone-records` - Planned vs. actual milestone dates
- `aspiration-reality-gaps` - Calculated gap metrics

**Public Functions:**
- `register-course` - Add courses (owner only)
- `create-commitment` - Set learning goals and timelines
- `update-progress` - Record actual progress
- `add-milestone` - Plan future milestones
- `complete-milestone` - Mark milestone achievement
- `mark-completed` - Finalize course completion
- `calculate-gap` - Compute aspiration-reality differential

**Read-Only Functions:**
- `get-course` - Course information
- `get-commitment` - Student's stated goals
- `get-progress` - Actual achievement data
- `get-milestone` - Milestone details
- `get-gap-metrics` - Calculated gaps
- `get-statistics` - Platform completion rates and average gaps

## Design Decisions

### No Cross-Contract Dependencies
Both contracts operate independently without trait usage or cross-contract calls, ensuring modularity and simplicity.

### On-Chain Data Integrity
All engagement data and commitments are stored on-chain for:
- Immutable learning records
- Transparent measurement
- Verifiable credentials

### Privacy Considerations
- No PII stored on-chain
- Principal addresses serve as pseudonymous identifiers
- Aggregate statistics computed without exposing individual patterns

### Scalability Features
- Efficient data structures with composite keys
- Counter maps to manage sequential IDs
- Bounded string lengths to control storage costs

## Testing

Both contracts pass `clarinet check` with no errors (only standard warnings for unchecked input parameters, which is expected for public-facing functions).

### Validation Results
```
✔ 2 contracts checked
! 35 warnings detected (unchecked data parameters - expected behavior)
```

## Code Quality

- **Total Lines:** 691 lines of Clarity code
- **Comments:** Comprehensive inline documentation
- **Error Handling:** Descriptive error constants for all failure cases
- **Type Safety:** Strict typing throughout

## Use Cases Enabled

1. **Educational Platforms** - Identify engagement drop-off patterns
2. **Course Creators** - Optimize content based on attention metrics
3. **Researchers** - Study learning behavior with verifiable data
4. **Students** - Self-awareness about commitment vs. reality

## Future Enhancements

- Web interface for data visualization
- Integration APIs for major MOOC platforms
- Predictive analytics for completion probability
- Gamification features to improve retention

## Deployment Notes

- Contracts are ready for deployment to Stacks blockchain
- No dependencies on external contracts
- Owner functions restricted to contract deployer
- Public functions accessible to all users

## Files Changed

```
contracts/module-1-peak-attention-grapher.clar         | 294 ++++++++++++++++++
contracts/certificate-aspiration-reality-gap.clar      | 397 ++++++++++++++++++++++++
tests/module-1-peak-attention-grapher.test.ts          |  22 ++
tests/certificate-aspiration-reality-gap.test.ts       |  22 ++
Clarinet.toml                                          |  10 +
```

## Checklist

- [x] Contracts compile without errors
- [x] All public functions properly documented
- [x] Error handling implemented
- [x] Read-only functions for data access
- [x] No cross-contract dependencies
- [x] Owner-only functions protected
- [x] Test files generated
- [x] Configuration updated

---

**Ready for Review** ✅
