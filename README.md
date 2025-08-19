# Ardent - Advanced Community Challenges and Mentorship Rewards

A decentralized platform built on Stacks blockchain that enables community-driven learning through challenges, mentorship programs, and progressive learning quests. Ardent serves as a subsidiary contract to SkillSats-Rewards, providing premium features for skill development and community engagement.

## Overview

Ardent creates an ecosystem where users can participate in challenges, mentor others, and progress through structured learning paths while earning rewards. The platform combines gamification with real educational value, fostering a collaborative learning environment.

## Core Features

### Community Challenges
Create and participate in various types of challenges to test skills and compete with others:

- **Individual Challenges**: Solo competitions focusing on personal skill demonstration
- **Team Challenges**: Collaborative efforts requiring group coordination
- **Community Challenges**: Large-scale events involving entire communities

**Key Features:**
- Customizable duration and participant limits
- Entry fees that contribute to reward pools
- Automated reward distribution based on performance
- Real-time submission and scoring system

### Mentorship Programs
Connect experienced users with learners through structured mentorship:

- **Flexible Duration**: Set custom mentorship periods
- **Session-Based Learning**: Track individual sessions with detailed notes
- **Rating System**: Mutual feedback between mentors and mentees
- **Performance Analytics**: Comprehensive statistics for both mentors and mentees

### Learning Quests
Progressive challenge system with structured learning paths:

- **Difficulty Levels**: Beginner, Intermediate, Advanced, and Expert tiers
- **Prerequisite System**: Unlock advanced quests by completing foundational ones
- **Progress Tracking**: Monitor advancement through quest steps
- **Reward Scaling**: Higher difficulty levels offer greater point rewards

## Challenge System

### Creating Challenges
Anyone can create challenges by specifying:
- Title and detailed description
- Challenge type (individual/team/community)
- Duration and maximum participants
- Entry fee structure

### Participation Flow
1. **Join Challenge**: Pay entry fee to participate
2. **Submit Entry**: Provide your solution or demonstration
3. **Evaluation**: Automatic or manual scoring
4. **Rewards**: Distributed based on performance ranking

### Reward Distribution
- **Winner**: 60% of total reward pool
- **Runner-up**: 25% of total reward pool  
- **Participation**: 15% split among other participants

## Mentorship Framework

### Program Structure
- Mentors set their rates per session
- Sessions are tracked with duration and notes
- Both parties can rate each other after completion
- Statistics track long-term mentorship performance

### Session Management
- Schedule sessions within mentorship duration
- Record completion with detailed mentor notes
- Award points based on session length and mentor rate
- Maintain comprehensive session history

## Quest Progression

### Quest Creation
Administrators can create learning quests with:
- Structured difficulty progression
- Prerequisite requirements
- Estimated completion time
- Step-by-step guidance

### User Progress
- Start quests after meeting prerequisites
- Track progress through individual steps
- Update completion percentage
- Receive rewards upon quest completion

## Point System and Rewards

### Multipliers
- **Challenge Completion**: 1.5x base points
- **Mentorship Completion**: 2.0x base points
- **Quest Base Points**: 500 points per quest

### Point Calculation
- Challenge points scale with difficulty and participation
- Mentorship points based on session duration and rates
- Quest rewards multiply by difficulty level

## Platform Features

### Community Leaderboards
Track top performers across different timeframes:
- Weekly rankings
- Monthly achievements  
- All-time statistics

### User Statistics
Comprehensive tracking includes:
- Total challenges participated and won
- Mentorship sessions given and received
- Quest completion rates
- Community engagement metrics

## Smart Contract Functions

### Public Functions
- `create-challenge`: Launch new community challenges
- `join-challenge`: Participate in existing challenges
- `submit-challenge-entry`: Submit solutions
- `create-mentorship`: Start mentorship programs
- `complete-mentorship-session`: Record session completion
- `create-quest`: Add new learning quests (admin only)
- `start-quest`: Begin quest progression
- `update-quest-progress`: Track advancement

### Read-Only Functions
- `get-challenge`: Retrieve challenge details
- `get-mentorship`: Access mentorship information
- `get-quest`: View quest specifications
- `get-user-quest-progress`: Check individual progress
- `get-user-mentorship-stats`: View mentorship statistics
- `get-platform-stats`: Access platform metrics

## Platform Administration

### Contract Management
- Set SkillSats-Rewards contract reference
- Configure platform fee percentages
- Manage community treasury
- Control quest creation and activation

### Fee Structure
- 5% platform fee on transactions
- Fees contribute to community treasury
- Treasury funds support platform development

## Technical Architecture

### Data Storage
- **Challenges**: Complete challenge metadata and participant tracking
- **Mentorship**: Program details, session records, and user statistics
- **Quests**: Learning path definitions and user progress
- **Leaderboards**: Community rankings and achievements

### Integration
- Designed to work with SkillSats-Rewards main contract
- Modular architecture for future feature expansion
- Comprehensive event tracking for analytics
