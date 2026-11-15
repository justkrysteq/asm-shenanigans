# Assembly Shenanigans

This is a repo with some small projects and exercises to learn assembly (MASM).

> [!NOTE]
> Instructions below are only for Nix users

## How to use

First you need to acknowledge that there is a strict project stucture.

Which looks like this:

```
asm-shenanigans/
├── build/
├── libraries/
├── src/
│   ├── x64/
│   └── x86/
│       ├── project1/
│       │   └── main.asm
│       └── utils/
│           └── function1.asm
└── tools/
```

You can make your projects in `x86/` or in `x64/` dirs, both work the same way for their respective architectures. Each dir allows to create `utils/` dir which is automatically included in every build, it mostly exists for utility functions, so there would be no need to copy useful functions to every project.

### Compilation

Every package you would need for this is included in a dev shell, enter one with:
```
nix develop
```

I've also included some aliases for compilation to speed up the work.

To compile and run x86 project with name `project1` run:
```
a project1
```

> [!NOTE]
> There is also an option to include a path if you have nested projects like: `a dir1/project1`

To compile and run x64 project with name `project2` run:
```
a64 project2
```

To clean build dir run:
```
c
```

For any other needs you can look into the Makefile which contains options to compile without running and debug.

### Support for C + MASM projects

> [!NOTE]
> It won't work out of the box, because for now it bases on 3GB of lib files copied from Visual Studio, so I naturally added them to .gitignore

You're gonna need a directory called `toolchain` with a layout like this:

```
toolchain
├── msvc
│   ├── include
│   └── lib
└── winsdk
    ├── Include
    │   ├── shared
    │   ├── ucrt
    │   └── um
    └── Lib
        ├── ucrt
        ├── ucrt_enclave
        └── um
```

You'll need to copy those dirs from a working Visual Studio installation.
