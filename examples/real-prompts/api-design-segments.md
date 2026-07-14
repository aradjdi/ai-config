# Example: API Design for User Segments

## Context
Building a new API endpoint for creating and managing user segments with complex filter logic.

## Prompt Used

```markdown
I need to design an API for creating user segments with complex filtering.

## Requirements
- Support AND/OR/NOT filter logic
- Multiple property types: built-in (session_count), custom (utm_source), defined fields
- Return estimated user count before saving
- Support segment scheduling (daily/weekly/monthly)
- Handle large segment evaluations efficiently

## Current Tech Stack
- Node.js + Express
- PostgreSQL
- TypeScript
- REST API (considering GraphQL later)

## Questions
1. Should segment preview be a separate endpoint or query param?
2. How to handle the estimated count for large datasets (millions of users)?
3. Should we use POST with filter in body or GET with complex query params?
4. How to version this API for future filter type additions?

Please design:
1. API endpoints (paths, methods, request/response)
2. Request validation strategy
3. Error handling approach
4. Performance considerations

Use REST best practices and OpenAPI-compatible design.
```

## Results

Got a comprehensive API design with:
- 3 endpoints: POST /segments, GET /segments/:id, POST /segments/preview
- Async job pattern for large segment evaluations
- Proper error codes (400, 422, 409)
- OpenAPI spec included
- Caching strategy for preview counts

## Lessons Learned

1. **Being specific about constraints** (millions of users) led to async job recommendation
2. **Asking about performance upfront** prevented having to redesign later
3. **Mentioning "OpenAPI-compatible"** ensured documentation-friendly design
4. **Asking for alternatives** (REST vs GraphQL) helped validate the choice

## Refinement Prompts

After initial design:

```markdown
The preview endpoint could get hit frequently. How should we:
1. Implement rate limiting?
2. Cache preview results?
3. Handle cache invalidation when filters change slightly?

Consider that users might tweak filters many times before saving.
```

This led to:
- Fingerprint-based cache key for filters
- 5-minute TTL on preview results
- Optimistic concurrency with ETags

## Related Files
- Implementation: `/api/segments/*`
- Tests: `/tests/api/segments.test.ts`
- Documentation: `/docs/api/segments.md`
