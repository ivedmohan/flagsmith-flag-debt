# Removing a settled flag from code

Keep the branch that matches the settled state, delete the other one and the lookup. Then delete anything that only existed for the flag: constants, imports, mocks, tests of the dead branch, comments that say "until X ships".

## JavaScript / TypeScript (flagsmith-js, flagsmith-nodejs, react)

```js
// before (settled ON)
if (flags.isFeatureEnabled(FLAGS.NEW_CHECKOUT)) { return twoStep(); }
return threeStep();
// after
return twoStep();

// before (settled OFF)
const theme = flags.isFeatureEnabled("holiday_theme") ? holiday : plain;
// after
const theme = plain;

// react: const { new_checkout } = useFlags(["new_checkout"])  -> drop the key, drop the hook if empty
```

## Python (flagsmith)

```py
if flags.is_feature_enabled("new_checkout"):   # settled ON -> keep body, drop the if
    ...
value = flags.get_feature_value("x")           # settled: inline the value everywhere
```

## Go / Java / .NET

Same shape: `IsFeatureEnabled("x")` becomes a literal, then let the compiler or linter point at unreachable code.

## Constants

If the name is held in a constant (`NEW_CHECKOUT: "new_checkout"`), `scripts/refs.sh` already lists the constant's uses. Delete the constant last, after its uses are gone, so the compiler catches anything missed.

## Tests

- Tests that mock the flag ON and OFF: keep the one matching the settled state, rewrite it without the mock, delete the other.
- A test file that becomes empty is deleted.

## Do not

- Do not touch flags with segment or identity overrides, even if the default is settled. Someone is still being targeted.
- Do not change the state of any flag in Flagsmith. Archiving is the only write this skill makes.
