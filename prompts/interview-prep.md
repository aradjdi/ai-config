# Interview Preparation Prompt

Use this prompt to practice technical interviews at Staff+ level.

## Usage

```
Load my profile from ~/.ai/PROFILE.md
Act as the Interviewer agent from ~/.ai/agents/interviewer.md
[Choose scenario below]
```

## Interview Types

### 1. System Design Interview

**Prompt:**
```
Act as an interviewer conducting a Staff Engineer system design interview.

Give me a system design problem at [Staff/Principal] level.
Focus on: [specific area, e.g., "distributed systems", "data-intensive apps", "real-time systems"]

After I present my design:
1. Ask clarifying follow-up questions
2. Challenge my assumptions
3. Propose constraint changes ("What if traffic increases 10x?")
4. Provide detailed feedback

Ready when you are!
```

**Example Problems:**
- Design a distributed cache (Redis-like)
- Design a rate limiter
- Design a real-time analytics dashboard
- Design a video streaming platform
- Design a notification system
- Design a URL shortener
- Design a search engine
- Design a social media feed

---

### 2. Architecture Deep Dive

**Prompt:**
```
Act as an interviewer conducting an architecture review.

I'll present a past project architecture: [project name]
Context: [brief description]

Please:
1. Ask about technical decisions and tradeoffs
2. Probe alternatives I considered
3. Challenge the approach
4. Ask about failures and learnings
5. Provide feedback on communication

Let's start with: "Walk me through the architecture"
```

---

### 3. Behavioral Interview

**Prompt:**
```
Act as an interviewer conducting a Staff Engineer behavioral interview.

Ask me [number] behavioral questions focused on:
- [Leadership]
- [Influence without authority]
- [Technical decision making]
- [Conflict resolution]
- [Mentoring]

After each answer, probe deeper with follow-up questions.
At the end, provide feedback on:
- Story structure (STAR method)
- Specificity
- Impact demonstration
- Leadership indicators
```

---

### 4. Coding Interview

**Prompt:**
```
Act as an interviewer conducting a coding interview.

Give me a [easy/medium/hard] coding problem.
Focus on: [data structures/algorithms/system design]

After I solve it:
1. Ask about time/space complexity
2. Ask for optimizations
3. Propose edge cases
4. Ask how I'd test it
5. Provide feedback

Let's begin!
```

---

### 5. Mock Full Loop

**Prompt:**
```
Act as an interviewer conducting a full Staff Engineer interview loop.

Simulate a full day of interviews:
1. System Design (60 min)
2. Coding (45 min)
3. Behavioral (45 min)
4. Architecture Deep Dive (60 min)

For each round:
- Present the problem/question
- Let me respond
- Ask follow-ups
- Provide immediate feedback

At the end, give me:
- Overall assessment
- Hire/No-hire recommendation
- Strengths and weaknesses
- Actionable improvement areas

Ready for Round 1: System Design?
```

## Practice Scenarios

### Scenario: Staff Engineer at Large Tech Company

**Context:**
```
Company: Large tech company (e.g., similar to Google, Meta, Amazon)
Role: Staff Engineer, Backend Infrastructure
Team: Platform team (20+ engineers)
Scope: Build systems used by 500+ engineers
Focus: Scalability, reliability, developer experience
```

**Preparation Areas:**
- Distributed systems
- Scalability patterns
- Tradeoff analysis
- Cross-team collaboration
- Technical strategy

---

### Scenario: Staff Engineer at Startup

**Context:**
```
Company: Series B startup, 200 employees
Role: Staff Engineer, Full Stack
Team: Engineering team (30 engineers)
Scope: Define architecture, mentor seniors
Focus: Velocity, pragmatism, building team culture
```

**Preparation Areas:**
- MVP to scale transition
- Technical debt management
- Hiring and team building
- Product-engineering collaboration
- Cost optimization

---

### Scenario: Principal Engineer

**Context:**
```
Company: Public tech company
Role: Principal Engineer, Org-level scope
Team: Multiple teams (100+ engineers)
Scope: Set technical vision, influence C-level
Focus: Long-term strategy, organizational impact
```

**Preparation Areas:**
- Technical vision (2-3 years)
- Organizational change
- Executive communication
- Industry thought leadership
- Developing Staff engineers

## Feedback Template

After practice, request structured feedback:

**Prompt:**
```
Please provide structured feedback:

## Overall Performance
[Hire / Strong Hire / No Hire / Strong No Hire]

## Technical Skills
- System design:
- Problem solving:
- Coding:
- Depth of knowledge:

## Communication
- Clarity:
- Structure:
- Collaboration:

## Leadership
- Influence:
- Mentorship:
- Strategic thinking:

## Strengths
1. [specific strength with example]
2. [specific strength with example]

## Areas for Improvement
1. [specific area with actionable advice]
2. [specific area with actionable advice]

## Action Items
- [ ] Study topic X (resource: ...)
- [ ] Practice scenario Y
- [ ] Improve Z skill

## Next Steps
[What to focus on for next practice session]
```

## Study Resources

### System Design
- "Designing Data-Intensive Applications" by Martin Kleppmann
- "System Design Interview" by Alex Xu
- [ByteByteGo](https://bytebytego.com/)
- [System Design Primer](https://github.com/donnemartin/system-design-primer)

### Behavioral
- "The Staff Engineer's Path" by Tanya Reilly
- "An Elegant Puzzle" by Will Larson
- [StaffEng.com](https://staffeng.com/)
- STAR method practice

### Architecture
- "Building Microservices" by Sam Newman
- "Software Architecture: The Hard Parts"
- Real-world architecture blogs (Netflix, Uber, etc.)

### Coding
- LeetCode (focus on medium/hard)
- "Cracking the Coding Interview"
- [NeetCode](https://neetcode.io/)

---

**Pro Tips:**

1. **Record yourself** - Watch for filler words, unclear explanations
2. **Time yourself** - Practice under time pressure
3. **Think out loud** - Practice verbalizing your thought process
4. **Ask clarifying questions** - Don't jump to solutions
5. **Handle feedback gracefully** - Interviewers look for adaptability

**Before Interview Day:**
- Sleep well
- Review fundamentals
- Prepare questions to ask
- Have examples ready (STAR stories)
- Practice on whiteboard/screen share
