# Example: Refactoring Complex React Component

## Context
Segment editor component grew to 800 lines with complex state management, poor testability, and performance issues.

## Prompt Used

```markdown
I have a complex React component that needs refactoring. Here's the situation:

## Current State
- 800 lines in single file
- Manages 15+ pieces of state
- Nested conditional rendering 5 levels deep
- Re-renders entire tree on any change
- Difficult to test (lots of mocking needed)

## Component: SegmentEditor
Purpose: UI for building user segment filters with AND/OR/NOT logic

Features:
- Add/remove filter groups
- Property selection (built-in, custom, defined)
- Operator selection (equals, greater than, contains, etc.)
- Value input (text, number, date, multi-select)
- Live preview of matching user count
- Validation and error display
- Save/cancel actions

## Tech Stack
- React 18 + TypeScript
- React Query for API
- No state management library
- Component testing with React Testing Library

## Current Issues
1. Performance: Re-renders everything on typing
2. Testability: Hard to test individual pieces
3. Maintainability: Too much logic in one place
4. Reusability: Can't reuse filter builder elsewhere

## Refactoring Goals
- Split into smaller, focused components
- Improve performance (memoization, proper key usage)
- Make it testable without complex mocks
- Extract reusable pieces
- Maintain current functionality

Please suggest:
1. Component architecture (how to split)
2. State management strategy (useState vs useReducer vs Context)
3. Performance optimization approach
4. Testing strategy for the refactored code

Show example code for the main component and 2-3 subcomponents.
```

## Results

Got a comprehensive refactoring plan:

1. **Component structure**:
   - `SegmentEditor` (orchestrator)
   - `FilterGroup` (AND/OR group)
   - `FilterCondition` (single condition)
   - `PropertySelector` 
   - `OperatorSelector`
   - `ValueInput`

2. **State management**: useReducer for filter state
3. **Performance**: React.memo on child components, useMemo for expensive calculations
4. **Testing**: Each component testable independently

## Follow-up Prompts

```markdown
The ValueInput component needs to handle different input types (text, number, date, multi-select) based on the property type.

Should this be:
A) One component with conditional rendering
B) Separate components (TextValueInput, NumberValueInput, etc.)
C) Composition pattern with shared wrapper

Show the recommended approach with TypeScript types.
```

Then:

```markdown
For the filter state reducer, how should I structure the actions?

Current filter structure:
{
  operator: 'AND',
  conditions: [
    { property: 'session_count', operator: '>=', value: 10 },
    { property: 'last_visit', operator: 'within_days', value: 30 }
  ]
}

Need actions for:
- Add condition
- Remove condition
- Update condition field
- Change group operator
- Add nested group
```

## Implementation Results

### Before (800 lines, 1 file)
- 5-10 second lag when typing in filters
- Couldn't test without full component tree
- Any change required reading entire file

### After (8 files, ~150 lines each)
- Instant typing response
- Each component tested independently
- 95% test coverage vs 40% before
- Reused FilterCondition in 2 other places

## Code Samples

### Before
```typescript
// SegmentEditor.tsx (800 lines)
export function SegmentEditor() {
  const [filters, setFilters] = useState(/* ... */);
  const [property, setProperty] = useState('');
  const [operator, setOperator] = useState('');
  const [value, setValue] = useState('');
  // ... 12 more state variables
  
  // Giant render with nested conditionals
  return (
    <div>
      {filters.map((group, i) => (
        <div>
          {group.operator === 'AND' ? 'AND' : 'OR'}
          {group.conditions.map((condition, j) => (
            <div>
              {/* 200 more lines of nested rendering */}
            </div>
          ))}
        </div>
      ))}
    </div>
  );
}
```

### After
```typescript
// SegmentEditor.tsx (main orchestrator)
export function SegmentEditor({ initialFilters }: Props) {
  const [state, dispatch] = useReducer(filterReducer, initialFilters);
  const { data: preview } = useSegmentPreview(state);
  
  return (
    <div>
      <FilterGroup
        filters={state}
        onUpdate={(filters) => dispatch({ type: 'SET_FILTERS', filters })}
      />
      <PreviewCount count={preview?.count} />
      <ActionButtons onSave={handleSave} onCancel={handleCancel} />
    </div>
  );
}

// FilterGroup.tsx (reusable component)
export const FilterGroup = memo(({ filters, onUpdate }: Props) => {
  const handleAddCondition = () => {
    onUpdate({
      ...filters,
      conditions: [...filters.conditions, emptyCondition()]
    });
  };
  
  return (
    <div>
      <GroupOperator value={filters.operator} onChange={handleOperatorChange} />
      {filters.conditions.map((condition, index) => (
        <FilterCondition
          key={condition.id}
          condition={condition}
          onChange={(updated) => handleConditionChange(index, updated)}
          onRemove={() => handleRemoveCondition(index)}
        />
      ))}
      <AddButton onClick={handleAddCondition} />
    </div>
  );
});
```

## Testing Improvement

### Before
```typescript
// Hard to test, needed full tree
it('should add condition', () => {
  const { container } = render(<SegmentEditor />);
  // Find deeply nested button
  // Click it
  // Assert on deeply nested result
  // Brittle and slow
});
```

### After
```typescript
// Easy to test individual pieces
it('should add condition', () => {
  const onUpdate = jest.fn();
  const { getByText } = render(
    <FilterGroup filters={emptyFilters} onUpdate={onUpdate} />
  );
  
  fireEvent.click(getByText('Add Condition'));
  
  expect(onUpdate).toHaveBeenCalledWith(
    expect.objectContaining({
      conditions: expect.arrayContaining([expect.any(Object)])
    })
  );
});
```

## Lessons Learned

1. **Describe the pain points clearly** (performance, testability) got targeted solutions
2. **Share component purpose and features** ensured nothing was lost in refactor
3. **Ask about architecture + testing together** got a holistic solution
4. **Request example code** made implementation straightforward
5. **Follow-up on specific details** (ValueInput approach, reducer actions) refined the design

## Performance Metrics

| Metric | Before | After |
|--------|--------|-------|
| Initial render | 450ms | 180ms |
| Re-render on typing | 200ms | <16ms |
| Test execution | 8.5s | 2.1s |
| Bundle size | +85KB | +42KB |

## Related PRs
- Refactor PR: #1245
- Performance improvements: #1246
- Extract FilterGroup: #1247
