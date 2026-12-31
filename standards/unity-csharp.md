# Unity and C# standards

Read this before writing or reviewing C#, a prefab or a scene. The project's own instructions
win over anything here.

## Type layout

A type with behaviour uses regions, in this order:

```
PUBLIC_VARS
PRIVATE_VARS
PROTECTED_VARS
UNITY_CALLBACKS
PUBLIC_METHODS
PROTECTED_METHODS
PRIVATE_METHODS
COROUTINES
UI_CALLBACKS
```

`PUBLIC_VARS`, `PRIVATE_VARS`, `PUBLIC_METHODS` and `PRIVATE_METHODS` appear in every such
type, empty or not. The rest appear when the type has them. Public properties live in
`PUBLIC_VARS`. A plain serialisation DTO with no behaviour has no regions at all.

One blank line between members. The first member follows its `#region` line directly.

## Naming

| Kind | Form |
| --- | --- |
| Private and protected fields | `_camelCase` |
| Properties, methods, types, events, constants, enum members | `PascalCase` |
| Parameters and locals | `camelCase` |
| Interfaces | `I` and `PascalCase` |

A boolean reads as an assertion: `_isSliding`, `HasSource`, `CanJump`. A field that maps to a
key a server or an external API fixes keeps that spelling.

Code, file, folder and asset names describe the mechanic, never a story, brand or marketing
name. Those belong in text that designers author.

A rename covers the fields, parameters and locals that carried the old word. Do not use
`[FormerlySerializedAs]`: rename, then assign the lost references again.

## Braces and bodies

Allman braces, always, including a one-line `if` and an early return. Expression bodies are
for one-line methods and property getters only.

## Serialized fields

- `[SerializeField] private` with a public getter, not a `public` field.
- Public fields are fine in a serialisation DTO, a private nested holder, and a wire DTO where
  the field name is the protocol.
- `[Tooltip]` only where the name cannot carry the meaning. `[Header]` sparingly.
- Every `ScriptableObject` a designer creates has `[CreateAssetMenu]` with a grouped path,
  `"<Project>/<Area>/<Name>"`.
- A new content variant that fits existing behaviour needs a new asset or prefab, not code.

Serialize explicit values on an enum that assets store, and append new members.

## Async and events

- `Task` based, with a `CancellationToken` on anything that can block.
- No `async void` except at a UI event boundary. No discarded tasks.
- Subscribe in `OnEnable` and unsubscribe in `OnDisable`, always paired.
- A component that disables itself and is woken by an event subscribes in `Awake` or an init
  method and unsubscribes in `OnDestroy`.

## Performance and logging

- Disable a component that has nothing to do, instead of returning early from `Update`.
- `Debug.Log` sits inside `#if UNITY_EDITOR || DEVELOPMENT_BUILD`, or in a method marked
  `[Conditional]`. `LogWarning` and `LogError` are not guarded and say what will go wrong.
- Debug UI sits behind the same guard. Gate the methods, not the type, and never a serialized
  object reference.

## Prefabs and scenes

- Change a prefab in the prefab, never by adding a component to an instance in a scene.
- A prefab references nothing outside itself.
- Set up Unity's YAML merge driver before merging scenes or prefabs.

## Architecture defaults for a new project

An existing project keeps its own architecture. In a new one:

- One assembly per subsystem. A core assembly depends on nothing, the others depend on it and
  not on each other, and one composition root wires them.
- No dependency injection framework until the composition root stops being enough.
- Cross-system events go through `ScriptableObject` event assets.
