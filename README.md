# Course-Enroll-Then-Forget-Learning-Platform

A blockchain-based system that tracks abandoned MOOCs (Massive Open Online Courses) and their motivational half-lives. This platform provides transparency and data-driven insights into online learning engagement patterns.

## Overview

The Course-Enroll-Then-Forget-Learning-Platform leverages Clarity smart contracts on the Stacks blockchain to create an immutable record of online learning behavior. By tracking course enrollments, engagement metrics, and completion rates, this system quantifies the often-observed phenomenon where learners enroll with enthusiasm but gradually lose momentum.

## Problem Statement

Online learning platforms face a critical engagement challenge:
- Students enroll in courses with high initial motivation
- Enthusiasm typically peaks during introductory content
- Engagement decays over time following predictable patterns
- The gap between intention and actual completion is substantial

This platform provides tools to measure, analyze, and understand these patterns.

## Smart Contracts

### 1. module-1-peak-attention-grapher

**Purpose**: Charts enthusiasm decay after the intro video

This contract tracks student engagement levels throughout a course, with particular focus on the dramatic drop-off that typically occurs after initial content consumption. It records:
- Enrollment timestamps
- Video view completion percentages
- Time spent on course materials
- Engagement scores over time
- Peak attention metrics

**Key Features**:
- Records granular engagement data points
- Calculates enthusiasm decay rates
- Identifies critical drop-off moments
- Generates attention curves for analysis

### 2. certificate-aspiration-reality-gap

**Purpose**: Quantifies distance between intention and completion

This contract measures the gap between students' stated goals and actual outcomes. It captures:
- Initial course completion commitments
- Projected completion timelines
- Actual progress milestones
- Final completion status
- Gap measurements between aspiration and reality

**Key Features**:
- Tracks goal-setting at enrollment
- Monitors progress against commitments
- Calculates completion probability scores
- Measures aspiration-reality differential

## Technical Architecture

### Blockchain Layer
- **Platform**: Stacks Blockchain
- **Language**: Clarity
- **Development Tool**: Clarinet

### Data Storage
All engagement data is stored on-chain to ensure:
- Immutability of learning records
- Transparent measurement of engagement
- Verifiable completion credentials
- Privacy-preserving analytics

## Use Cases

1. **Educational Platforms**: Identify where students disengage and optimize content placement
2. **Course Creators**: Understand engagement patterns to improve course design
3. **Researchers**: Study online learning behavior with verifiable data
4. **Students**: Gain self-awareness about their learning patterns

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/ibrahimumar84575-debug/Course-Enroll-Then-Forget-Learning-Platform.git

# Navigate to project directory
cd Course-Enroll-Then-Forget-Learning-Platform

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Open Clarinet console
clarinet console
```

## Contract Interactions

### Enrolling in a Course
Users can enroll in tracked courses by calling the enrollment functions, which record their initial commitment and timestamp.

### Recording Engagement
Periodic engagement data points are recorded as users interact with course materials, building a complete attention profile.

### Measuring Completion Gap
At any point, users or platforms can query the gap between stated goals and current progress.

## Data Privacy

While engagement metrics are recorded on-chain, the system is designed with privacy considerations:
- Personal identifiable information is never stored on-chain
- User addresses serve as pseudonymous identifiers
- Aggregate statistics can be computed without exposing individual patterns

## Roadmap

- [x] Core contract development
- [ ] Web interface for data visualization
- [ ] Integration with major MOOC platforms
- [ ] Machine learning models for engagement prediction
- [ ] Gamification features to improve completion rates

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

MIT License - see LICENSE file for details

## Acknowledgments

This project acknowledges the real challenge of online learning completion rates and aims to bring data-driven transparency to understanding and solving this problem.

## Contact

For questions or feedback, please open an issue on GitHub.
