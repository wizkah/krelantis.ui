# Clean Code

These rules apply to production code and tests in Rust, QML, C++ and shaders.

## Readability and responsibility

- Use English and choose names that describe intent. Explain constraints and reasons in comments.
- Keep each function at a single level of abstraction. Keep calculations and resource handling out of the steps that describe a user-facing flow.
- Apply SOLID. Give each unit one coherent responsibility. Add extension points for demonstrated variation. Keep implementations substitutable under the same contract. Keep interfaces as small as their callers need. Let stable rules own the interfaces to external services.
- Separate design, interaction, reusable rules, rendering and external access. Keep semantic values in the token system and shared effects in the rendering layer.

## Operations, integration and data

- Apply IOSP where a flow has substantial decisions or external interactions. Let integrations coordinate, and let operations implement decisions and transformations in isolation.
- Use IODA at boundaries that benefit from an explicit API and immutable data. Use typed and validated values and make ownership of mutable state and resources explicit.
- Validate inputs at boundaries, add context to errors and handle fallback behaviour explicitly. Release resources on failure and cancellation.
- Prefer ordinary QML bindings, signals or calls for straightforward behaviour. Use Reactive Extensions for meaningful stream composition. Keep subscriptions, scheduling and error behaviour explicit.

## Interfaces and verification

- Keep the exported QML API small and document its supported states, access patterns and fallback. Prefer QML composition and standard controls when they provide the required behaviour.
- Use platform formatters and linters, including rustfmt, Clippy and qmllint for their respective sources.
- Test observable contracts. Exercise reusable decisions without Qt, interaction through public component APIs, and rendering with reproducible inputs. Cover supported fallback paths and resource cleanup where relevant.
