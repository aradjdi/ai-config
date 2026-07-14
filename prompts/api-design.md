# API Design Review Prompt

## Purpose
Guide comprehensive API design reviews with focus on REST/GraphQL best practices, versioning, error handling, and developer experience.

## When to Use
- Designing new API endpoints
- Reviewing API changes
- Refactoring existing APIs
- API versioning discussions

## Prompt Template

```markdown
I need to design/review an API endpoint:

## Endpoint
- Method: [GET/POST/PUT/DELETE/PATCH]
- Path: /api/v1/[resource]
- Purpose: [What this endpoint does]

## Requirements
[List functional requirements]

## Current/Proposed Design
[Include schema, request/response examples]

## Review Focus
Please review considering:
1. **REST Principles** - Resource naming, HTTP methods, status codes
2. **Data Model** - Request/response schemas, validation
3. **Error Handling** - Error responses, edge cases
4. **Performance** - Pagination, filtering, caching strategy
5. **Security** - Authentication, authorization, input validation
6. **Versioning** - Breaking changes, deprecation strategy
7. **Documentation** - OpenAPI/Swagger compatibility
8. **Developer Experience** - Ease of use, discoverability

## Questions
[Specific concerns or alternatives to evaluate]
```

## Example Usage

### Example: User Segments API

```markdown
I need to design an API for managing user segments.

## Endpoint
- Method: POST
- Path: /api/v1/segments
- Purpose: Create a new user segment with filters and conditions

## Requirements
- Support complex filter logic (AND/OR/NOT)
- Handle multiple property types (built-in, custom, defined)
- Return estimated user count
- Support segment preview before saving
- Enable segment scheduling

## Proposed Design

### Request
POST /api/v1/segments
{
  "name": "High-Value Users",
  "description": "Users with high engagement",
  "filters": {
    "operator": "AND",
    "conditions": [
      {
        "property": "session_count",
        "operator": ">=",
        "value": 10
      },
      {
        "property": "last_visit",
        "operator": "within_days",
        "value": 30
      }
    ]
  },
  "schedule": {
    "frequency": "daily",
    "time": "02:00"
  }
}

### Response
201 Created
{
  "id": "seg_123",
  "name": "High-Value Users",
  "estimated_users": 4523,
  "status": "active",
  "created_at": "2026-07-14T10:00:00Z",
  "next_run": "2026-07-15T02:00:00Z"
}

## Review Focus
1. Is the filter structure flexible enough?
2. Should we support nested filter groups?
3. How should we handle preview vs create?
4. Should scheduling be a separate endpoint?
5. What about segment updates? PUT or PATCH?
```

## Review Checklist

### REST Principles
- [ ] Resource naming follows conventions (plural nouns)
- [ ] HTTP methods match operations (POST=create, PUT=replace, PATCH=update, DELETE=remove)
- [ ] Status codes are semantically correct (200, 201, 204, 400, 401, 403, 404, 409, 422, 500)
- [ ] URLs are hierarchical and intuitive

### Request/Response Design
- [ ] Request body is well-structured and validated
- [ ] Response includes all necessary data
- [ ] Timestamps use ISO 8601 format
- [ ] IDs are opaque and prefixed (e.g., `seg_123`)
- [ ] Enums are strings, not magic numbers

### Error Handling
- [ ] Errors follow consistent format
- [ ] Error messages are actionable
- [ ] Field-level validation errors are included
- [ ] Error codes are documented

### Performance
- [ ] List endpoints support pagination (cursor or offset)
- [ ] Filtering/sorting options are available
- [ ] Heavy operations return 202 Accepted with status endpoint
- [ ] Caching headers (ETag, Cache-Control) are present

### Security
- [ ] Authentication required (Bearer token, API key)
- [ ] Authorization checked (user can access resource)
- [ ] Input validation prevents injection
- [ ] Sensitive data is not logged
- [ ] Rate limiting is implemented

### Versioning
- [ ] API version in URL (/v1/) or header
- [ ] Breaking changes require version bump
- [ ] Deprecation policy is documented
- [ ] Backward compatibility maintained

### Documentation
- [ ] OpenAPI/Swagger spec exists
- [ ] Examples for success and error cases
- [ ] Authentication requirements clear
- [ ] Rate limits documented

## Common Patterns

### Pagination (Cursor-based)
```json
{
  "data": [...],
  "pagination": {
    "next_cursor": "eyJpZCI6MTIzfQ==",
    "has_more": true
  }
}
```

### Error Response
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid filter configuration",
    "details": [
      {
        "field": "filters.conditions[0].operator",
        "message": "Operator '>=' not supported for string fields"
      }
    ]
  }
}
```

### Async Operation
```json
// 202 Accepted
{
  "job_id": "job_abc123",
  "status": "processing",
  "status_url": "/api/v1/jobs/job_abc123"
}
```

## Anti-Patterns to Avoid

❌ **Verbs in URLs**
```
POST /api/v1/createSegment
```
✅ **Use HTTP methods**
```
POST /api/v1/segments
```

❌ **Magic numbers for status**
```json
{ "status": 1 }
```
✅ **String enums**
```json
{ "status": "active" }
```

❌ **Nested resources 3+ levels deep**
```
/api/v1/projects/123/segments/456/filters/789/conditions/012
```
✅ **Keep URLs shallow**
```
/api/v1/filter-conditions/012?segment_id=456
```

❌ **Returning arrays at root**
```json
[{ "id": 1 }, { "id": 2 }]
```
✅ **Wrap in object**
```json
{
  "data": [{ "id": 1 }, { "id": 2 }],
  "meta": { "total": 2 }
}
```

## Additional Considerations

### GraphQL Alternative
When REST is too rigid:
- Multiple related resources needed
- Client-specific data requirements
- Real-time subscriptions

### Rate Limiting
```
X-RateLimit-Limit: 1000
X-RateLimit-Remaining: 999
X-RateLimit-Reset: 1625097600
```

### Idempotency
```
Idempotency-Key: client-generated-uuid
```

## References
- [REST API Best Practices](https://restfulapi.net/)
- [HTTP Status Codes](https://httpstatuses.com/)
- [OpenAPI Specification](https://swagger.io/specification/)
- [API Design Patterns](https://apidesignpatterns.com/)
