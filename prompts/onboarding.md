# Team Onboarding Prompt

## Purpose
Generate personalized onboarding plans for new team members with focus on codebase familiarization, tooling setup, and team integration.

## When to Use
- New engineer joining team
- Intern onboarding
- Role transition (backend → frontend, etc.)
- Cross-team collaboration setup

## Prompt Template

```markdown
I need to create an onboarding plan for:

## New Team Member
- Name: [Name]
- Role: [Engineer level, specialty]
- Start Date: [Date]
- Background: [Previous experience, skills]

## Our Team/Project
- Team: [Team name and mission]
- Tech Stack: [Languages, frameworks, tools]
- Codebase: [Main repositories]
- Development Environment: [Mac/Linux/Windows, tools]

## Onboarding Goals
- [ ] Environment setup
- [ ] First contribution
- [ ] Understand architecture
- [ ] Meet the team
- [ ] Learn workflows

## Timeline
[How long: 1 week, 2 weeks, 30 days]

Please create:
1. Week-by-week onboarding schedule
2. Technical setup checklist
3. Learning resources
4. First tasks/projects
5. Success criteria
```

## Onboarding Plan Template

```markdown
# Onboarding Plan: [Name]

**Role:** [Senior Frontend Engineer]
**Team:** [User Lifecycle]
**Start Date:** [2026-07-15]
**Buddy:** [Assigned buddy name]
**Manager:** [Manager name]

---

## Goals

### Week 1: Setup & Orientation
- ✅ Get access to all tools and systems
- ✅ Setup development environment
- ✅ Understand team mission and roadmap
- ✅ Make first small contribution

### Week 2-3: Dive Deeper
- ✅ Understand codebase architecture
- ✅ Ship a feature to production
- ✅ Participate in team ceremonies
- ✅ Shadow oncall rotation

### Week 4: Ramp Up
- ✅ Own a small project end-to-end
- ✅ Present work to team
- ✅ Start contributing to design discussions
- ✅ Be productive independently

---

## Week 1: Setup & Orientation

### Day 1: Welcome 🎉
- [ ] HR onboarding and paperwork
- [ ] Meet your manager (1:1)
- [ ] Meet your buddy
- [ ] Get laptop and setup accounts
- [ ] Join Slack channels: #user-lifecycle, #engineering, #random
- [ ] Read team charter and mission

**Resources:**
- [Team Charter](https://wiki.company.com/teams/user-lifecycle)
- [Engineering Handbook](https://wiki.company.com/engineering)

### Day 2-3: Environment Setup
- [ ] Install development tools
- [ ] Clone repositories
- [ ] Run the application locally
- [ ] Setup database and test data
- [ ] Configure IDE (VS Code)
- [ ] Setup authentication (VPN, SSO)

**Setup Checklist:**
```bash
# Install Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Node.js
brew install node@20

# Install tools
brew install git gh docker postgresql redis

# Clone repos
gh repo clone contentsquare/app-frontends
gh repo clone contentsquare/app-services

# Install dependencies
cd app-frontends && pnpm install
cd app-services && pnpm install

# Setup database
createdb app_development
pnpm run db:migrate
pnpm run db:seed

# Run the app
pnpm run dev
```

**Verification:**
- [ ] Can access http://localhost:3000
- [ ] Can login with test account
- [ ] Can run tests: `pnpm test`

### Day 4-5: Codebase Exploration
- [ ] Read architecture documentation
- [ ] Explore key services and modules
- [ ] Review recent PRs
- [ ] Watch team demos (last 3 recordings)

**Architecture Overview:**
- **Frontend:** React + TypeScript, MFE architecture
- **Backend:** Node.js + PostgreSQL, microservices
- **Infrastructure:** Kubernetes on AWS, GitHub Actions CI/CD

**Key Directories:**
```
app-frontends/
├── packages/
│   ├── segments-v2/        # Your team's main MFE
│   ├── shared-ui/          # Shared components
│   └── api-client/         # API integration
```

**Reading List:**
1. [System Architecture](https://wiki.company.com/arch)
2. [Micro-Frontend Guide](https://wiki.company.com/mfe)
3. [API Documentation](https://api-docs.company.com)
4. [Testing Guide](https://wiki.company.com/testing)

### First Task: Fix a Good First Issue
- [ ] Browse issues tagged `good-first-issue`
- [ ] Pick one, ask questions if needed
- [ ] Make the fix
- [ ] Open a PR
- [ ] Get it reviewed and merged

**Example Issues:**
- [#1234] Update error message text
- [#1235] Add loading state to button
- [#1236] Fix TypeScript type warning

---

## Week 2: Deeper Dive

### Monday: Team Rituals
- [ ] Join sprint planning
- [ ] Join standup (daily)
- [ ] Understand team's agile process

### Tuesday-Thursday: Feature Development
- [ ] Pick a small feature from backlog
- [ ] Design and implement
- [ ] Write tests
- [ ] Open PR for review

**Suggested First Feature:**
Add "Export to CSV" button to segment list page.

**Steps:**
1. Add button component
2. Implement CSV generation
3. Wire up to backend API
4. Add loading/error states
5. Write unit + integration tests
6. Update documentation

**Success Criteria:**
- Code passes all tests
- PR approved by 2 engineers
- Feature flagged and deployed to staging
- Demoed to team

### Friday: Learning & Shadowing
- [ ] Shadow on-call engineer (if applicable)
- [ ] Review production alerts and dashboards
- [ ] Join incident retrospective
- [ ] Read postmortems from last 3 months

---

## Week 3: Production Deployment

### Monday-Wednesday: Ship the Feature
- [ ] Address PR feedback
- [ ] Merge to main
- [ ] Monitor CI/CD pipeline
- [ ] Deploy to production
- [ ] Monitor metrics and errors

**Deployment Checklist:**
- [ ] Feature flag created
- [ ] Rollout plan documented
- [ ] Monitoring dashboard ready
- [ ] Rollback plan clear
- [ ] On-call aware of deployment

### Thursday: Team Demo
- [ ] Present your work to the team
- [ ] Show the feature live
- [ ] Discuss challenges and learnings
- [ ] Get feedback

### Friday: Retro & Planning
- [ ] Participate in team retrospective
- [ ] Share onboarding feedback
- [ ] Plan next project with manager

---

## Week 4: Independent Work

### Project: Own a Small Feature End-to-End
Work with your manager to identify a project you can own:
- Should take 1-2 weeks
- Has clear requirements
- Touches multiple parts of the system
- Visible impact

**Example Projects:**
- Implement segment duplication feature
- Add bulk edit for user properties
- Create new dashboard widget
- Optimize slow segment filter query

### Responsibilities:
- [ ] Gather requirements
- [ ] Write technical design doc
- [ ] Break down into tasks
- [ ] Implement and test
- [ ] Deploy and monitor
- [ ] Document and demo

---

## People to Meet

### Week 1
- [ ] Manager: [Name] - 1:1 introduction
- [ ] Buddy: [Name] - Daily check-ins
- [ ] PM: [Name] - Product overview

### Week 2
- [ ] Tech Lead: [Name] - Architecture deep dive
- [ ] Frontend Engineer: [Name] - React patterns
- [ ] Backend Engineer: [Name] - API design

### Week 3
- [ ] Designer: [Name] - Design system
- [ ] QA: [Name] - Testing strategy
- [ ] DevOps: [Name] - Deployment process

### Week 4
- [ ] Other team leads - Cross-team collaboration

---

## Learning Resources

### Must Read (Week 1)
- [Company Engineering Principles](https://wiki.company.com/principles)
- [Team README](https://github.com/contentsquare/team-docs/user-lifecycle)
- [Development Workflow](https://wiki.company.com/workflow)

### Should Read (Week 2-3)
- [React Best Practices](https://wiki.company.com/react)
- [TypeScript Style Guide](https://wiki.company.com/typescript)
- [API Design Guidelines](https://wiki.company.com/api)
- [Testing Strategy](https://wiki.company.com/testing)

### Nice to Read (Week 4+)
- [Performance Optimization](https://wiki.company.com/performance)
- [Security Best Practices](https://wiki.company.com/security)
- [Micro-Frontend Architecture](https://wiki.company.com/mfe)

### Videos
- [System Architecture Overview](https://company.zoom.us/rec/...) - 30 min
- [Segment Builder Deep Dive](https://company.zoom.us/rec/...) - 45 min
- [Recent Team Demos](https://company.zoom.us/rec/...) - Various

---

## Tools & Access

### Development
- [ ] GitHub access ([@username])
- [ ] Figma design files
- [ ] Datadog monitoring
- [ ] Sentry error tracking
- [ ] Linear/Jira project board

### Communication
- [ ] Slack workspace
- [ ] Zoom account
- [ ] Google Calendar access
- [ ] Email distribution lists

### Infrastructure
- [ ] AWS console access (if needed)
- [ ] Kubernetes dashboard
- [ ] VPN setup
- [ ] Database read access

---

## Success Criteria

### End of Week 1
- ✅ Can run the application locally
- ✅ Made first contribution (small fix or docs)
- ✅ Understand team structure and goals

### End of Week 2
- ✅ Shipped a feature to production
- ✅ Comfortable with dev workflow
- ✅ Participated in all team ceremonies

### End of Week 4
- ✅ Working independently on features
- ✅ Contributing to design discussions
- ✅ Helping review others' PRs
- ✅ Feel comfortable asking questions

### End of 90 Days
- ✅ Fully productive team member
- ✅ Owned multiple features end-to-end
- ✅ Deep understanding of system architecture
- ✅ Mentoring newer team members

---

## Feedback Checkpoints

### Week 1 (Friday)
Quick check-in with buddy:
- How's setup going?
- Any blockers?
- Questions about the team/codebase?

### Week 2 (Friday)
1:1 with manager:
- Progress on first feature?
- Understanding of architecture?
- Comfort level with team?

### Week 4 (Friday)
Formal 30-day review:
- Review success criteria
- Discuss career goals
- Plan next quarter

---

## Tips for Success

### Ask Questions!
- No question is too small
- Use #ask-engineering Slack channel
- Ping your buddy anytime

### Document as You Learn
- Keep notes on things that confuse you
- Suggest documentation improvements
- Help the next person onboard

### Pair Program
- Schedule pairing sessions with teammates
- Learn by doing together
- Great way to understand patterns

### Take Breaks
- Don't try to learn everything at once
- Onboarding is marathon, not sprint
- Ask for help when overwhelmed

---

## Your Buddy's Role

Your buddy will:
- ✅ Answer daily questions
- ✅ Review your PRs thoroughly
- ✅ Introduce you to team members
- ✅ Share unwritten team norms
- ✅ Have daily check-ins (first 2 weeks)
- ✅ Be your go-to person

---

## Manager's Role

Your manager will:
- ✅ Set expectations and goals
- ✅ Weekly 1:1s
- ✅ Unblock you when stuck
- ✅ Connect you with right people
- ✅ Review progress at 30/60/90 days
- ✅ Support your career growth

---

## Feedback for Onboarding Team

After 30 days, please share:
- What went well?
- What was confusing?
- What should we improve?
- What docs were missing?
- How was the timeline?

[Feedback Form](https://forms.company.com/onboarding-feedback)
```

## Onboarding Anti-Patterns

### ❌ Too Much Too Fast
Don't overwhelm with:
- 50 wiki pages to read
- 10 repos to clone
- Complex architecture diagrams

### ❌ Sink or Swim
Don't leave new hires to figure everything out alone.

### ❌ No Clear First Task
"Just look around" is not a plan.

### ❌ Perfectionism
First PR doesn't need to be perfect. Learning is the goal.

## Quick Onboarding Checklist

```markdown
## Day 1
- [ ] Laptop and accounts
- [ ] Meet manager and buddy
- [ ] Join Slack channels
- [ ] Read team charter

## Week 1
- [ ] Setup dev environment
- [ ] Run app locally
- [ ] Make first small contribution
- [ ] Meet key team members

## Week 2
- [ ] Ship feature to production
- [ ] Understand architecture
- [ ] Join all team meetings

## Week 4
- [ ] Own project end-to-end
- [ ] Work independently
- [ ] Help others
```

## References
- [GitLab Onboarding](https://about.gitlab.com/handbook/people-group/general-onboarding/)
- [Atlassian Onboarding Playbook](https://www.atlassian.com/team-playbook/plays/new-hire-onboarding)
