# krelantis::ui – Architecture

## Goals and constraints

The deliverable is a reusable design system for Krelantis desktop applications. Its priorities are consistent theming across applications, accessible interaction and functional 2D controls across supported renderers. Start with design tokens and theme resolution, then build a standard control and prove that an independent consumer can import it from the built package.

Qt Quick and QML provide interaction and presentation. Use Rust for reusable computations and rules that can be tested independently of Qt. Use C++ where a Qt or graphics integration requires it and GLSL for shaders. The library shares one repository with a separately built gallery. Application features, domain models, settings persistence and engine integration belong to the consuming applications. See [ADR 001](adr/001-component-library-and-gallery.md).

## C1 · System context

The UI library and gallery form the system in scope. An application embeds the library and supplies its theme preferences and application state. Developers and designers use the gallery to inspect components and reproduce their states.

```mermaid
flowchart LR
    app_user(["Application user"])
    maintainer(["Application developer or designer"])
    host["Krelantis desktop application<br/>External software system"]
    ui["krelantis::ui<br/>Design system and component gallery"]
    app_user -->|Operates| host
    maintainer -->|Explores and verifies components| ui
    host -->|Embeds components and supplies theme choices| ui
```

In the structural diagrams, rounded nodes represent people and rectangles represent software. Solid arrows describe use or dependencies. Dashed arrows describe packaging or optional integration.

## C2 · Runtime and build artifacts

The gallery provides a reference runtime. The product host runs its own process and loads the same separately built Qt Quick module. The module runs in the consumer's Qt process. The working QML import URI is `krelantis.ui`.

```mermaid
flowchart LR
    host["Product host process<br/>External Qt Quick application"]
    subgraph project["krelantis::ui project"]
        gallery["Gallery process<br/>Qt Quick executable and sample data"]
        package["krelantis.ui<br/>Reusable QML module artifact"]
        avatar["Optional avatar extension<br/>Separate build target when introduced"]
    end
    gallery -->|Imports public QML types| package
    host -->|Imports public QML types| package
    gallery -.->|May load in the same process| avatar
    host -.->|May load in the same process| avatar
    avatar -->|Uses the shared theme and presentation contracts| package
```

The 2D module must load and remain functional without Qt Quick 3D or avatar assets. Keep 3D rendering, avatar assets and any Rust adapter in an optional build target when they are needed. The gallery can exercise the basic module with only its public import and sample data.

## C3 · Components inside the QML module

```mermaid
flowchart LR
    consumer["Gallery or product host"]
    subgraph qml_module["krelantis.ui module"]
        controls["Controls and compositions<br/>QML and Qt Quick Controls"]
        theme["Theme resolver<br/>Effective semantic values"]
        tokens["Token catalogue<br/>Palette, typography, spacing and motion defaults"]
        policy["Effect and motion policy<br/>Effective profile and capabilities"]
        rendering["Materials and rendering<br/>QML, optional shaders and 2D fallback"]
    end
    consumer -->|Uses properties and signals| controls
    consumer -->|Supplies scoped overrides| theme
    consumer -->|Supplies policy preferences| policy
    controls -->|Reads semantic roles| theme
    theme -->|Resolves documented defaults| tokens
    controls -->|Requests an effect by intent| rendering
    rendering -->|Reads material values| theme
    rendering -->|Checks permitted effects| policy
```

| Component | Responsibility and input |
|---|---|
| Token catalogue | Store shared values and default role mappings. Record the value type, unit where applicable, and purpose of each documented key. |
| Theme resolver | Resolve semantic roles such as surface, text, focus and status from the selected theme or colour family and applicable overrides. Publish effective values through QML bindings. |
| Controls and compositions | Own layout, input and accessible state. Prefer styled Qt Quick Controls for standard keyboard and accessibility behaviour. Expose semantic properties and signals. |
| Effect and motion policy | Combine host preferences and rendering capabilities. Treat Reduced Motion separately from the effect profile. |
| Materials and rendering | Own shared shader code, optional rendering resources and functional static 2D fallback. |

## Runtime scenarios

### Resolve a theme and update a component

1. Select the module defaults and the host's colour family. Resolve each semantic role from the nearest scoped override, then the host theme override, then its colour-family or shared default. An omitted override inherits the next applicable value. Keep valid values such as zero for spacing or duration.
2. A component binds to the effective role values. Its interaction state selects the relevant roles, such as a disabled text or focus colour. Palette entries stay behind the theme contract.
3. When the host changes the theme, inherited roles update through bindings. Explicit local overrides remain in force. Labels, focus and keyboard operation remain available throughout the change.

### Update effect parameters at runtime

Every public effect parameter can be changed while the application is running. Document each parameter's type, supported range or values, and when its change takes effect. [ADR 003](adr/003-runtime-effect-parameters.md) records the decision.

| Parameter | When the change takes effect |
|---|---|
| Continuous values such as intensity, colour, speed and scanline density | Apply changes while the control is being adjusted. The next rendered frame uses the latest value when the effect is active and supported. Use the existing rendering resources. |
| Effect enablement, effect profiles and Reduced Motion | Apply the policy change at runtime. Activate or release the affected effects and resources. |
| Values that require new rendering resources, such as render resolution or the number of passes when exposed publicly | Apply committed changes at runtime. Coalesce intermediate changes, for example by applying a slider value on release, before recreating the affected resources. |

Keep shader variants and internal buffer sizes private. Effects Off and Reduced Motion take precedence over individual settings. Retain the requested settings while the policy suppresses an effect or its motion and apply them again when permitted.

### Degrade rendering when effects are unavailable

1. The host supplies its effect profile and motion preference. The renderer considers backend capabilities before creating optional resources.
2. When effects are turned off, remove optional render passes, intermediate textures and effect timers. Keep the static surface and visible state indicators. Apply the same static rendering path when the backend cannot supply the requested effect.
3. Pause optional animation while the relevant view is hidden or the window is minimized. Reduced Motion also suppresses decorative motion when the surface is visible. An avatar uses a static portrait or labelled placeholder when 3D is unavailable.

## Cross-cutting decisions

### Clean Architecture, IOSP and IODA

Keep reusable rules independent of Qt and let use cases define the ports they require. Where IODA helps, pass immutable data through a small API and use IOSP to separate orchestration from calculations. An avatar request integration can load a versioned asset catalogue through a port and pass it with the request to a deterministic operation. The Qt adapter presents the resulting descriptor as properties, signals or a model and resolves rendering resources. Qt/C++ types, I/O and resource lifetime stay at the relevant adapter boundary. Direct bindings and signals handle simple controls.

### State and events

Use QML bindings and Qt signals for local visual state and events. Use Reactive Extensions in Rust where stream composition has a concrete benefit, such as coalescing bursts of updates. Keep Rx types inside their implementation and ordinary requests as calls. Define ordering, error handling, cancellation and ownership for each stream. Marshal asynchronous updates to the Qt object's owning thread and release subscriptions when their owner is disposed. Keep per-frame animation and mesh updates on the rendering side of the bridge.

## Deployment and public contract

Start with a separately consumable Qt 6 module built by CMake. Cargo builds and checks any independent Rust code. Compile shaders at build time with Qt Shader Tools. Verify an independent host's use of the built module and its resources, then verify the packaged host on the platforms claimed for release. [ADR 002](adr/002-qt-build-and-rust-integration.md) records the toolchain and distribution decisions and the proposed Rust integration.

The public contract covers exported QML types, their properties, signals and semantics, and documented theme keys. Document supported states, input and accessibility behaviour, effects and fallback for each component. Keep rendering resources and implementation types internal. Tag releases and explain any breaking changes with migration guidance.

## Quality scenarios

| Goal | Scenario and acceptance |
|---|---|
| Theming | Switch colour family in the gallery and in a separate consumer. Inherited roles follow the new theme. A local focus override remains effective and sibling controls keep their own inherited values. |
| Accessible interaction | Navigate and activate a standard control with the keyboard. Its enabled, disabled and focused states remain distinguishable without colour, glow or animation. Check accessible name and role, and evaluate text and focus contrast after compositing. |
| Live effect settings | Exercise each public effect parameter in the gallery. Verify continuous changes while dragging, policy switches at runtime and resource changes on commit. Toggle Effects Off and Reduced Motion, verify the policy takes precedence, then verify the requested settings take effect again when allowed. |
| Functional fallback | Start the same 2D sample with the software renderer and turn effects off on a supported graphics backend. Verify that controls remain operable and that optional rendering resources and timers are inactive. |
| Packaging | Run an independent host using the built module with its declared runtime dependencies. Verify that imports and packaged resources are available without access to the source tree. |
| Rendering cost | On each supported backend, measure frame time, resource use and idle activity in representative scenes. Exercise resize and repeated effect-profile switching. Record hardware, Qt version, renderer and coverage separately from headless checks. |

Use Qt Quick interaction tests and controlled visual baselines for representative states. When a Rust adapter is introduced, add Rust unit tests for deterministic rules and adapter tests for data conversion and lifecycle.

## Open decisions and risks

- **Platform support.** The module is built, tested and packaged for Windows, Linux and macOS as recorded in [ADR 002](adr/002-qt-build-and-rust-integration.md). The Gallery and the visual appearance still need verification on Linux and macOS, and the macOS library is not signed or notarised.
- **Rendering cost and fallback.** The effect set and profile budgets depend on measurements on target hardware. Keep optional rendering behind the policy and shared rendering boundary so controls remain usable if an effect is omitted.
- **Rust bridge and optional avatar extension.** Validate conversion, object lifetime and UI-thread handoff on the first feature that needs the bridge. Choose the 3D assets, renderer and distribution rights before shipping the extension.

The organization follows the [arc42 documentation sections](https://docs.arc42.org/). The structural diagrams use the [C4 levels of abstraction](https://c4model.com/diagrams).
