# Building and Developing an Agent

## Introduction
EOS SDK lets you develop agents on any 32-bit Linux environments, making it easy to compile and test new programs. This is because the SDK is simply a collection of C++ header files. On a real switch or vEOS instance, these headers are exposed in the library `libeos.so`, provided by the `EosSdk.i686.rpm` extension, and contain the implementation for communicating with Sysdb and the rest of EOS. However, in your development environment, these headers are backed by stubbed-out functionality provided by the `EosSdk-stubs.tar.gz` bundle, and is free from any EOS-specific dependencies. Your agent builds against this stub library and produces a binary executable that, when copied to the switch, dynamically links against the full `libeos.so` implementation.

This [GitHub repository](https://github.com/aristanetworks/EosSdk/) contains the entirety of the [headers](https://github.com/aristanetworks/EosSdk/tree/master/eos), stub implementation and examples. To develop against a specific version of the SDK, you can view and download a tarball from the [releases page](https://github.com/aristanetworks/EosSdk/releases). We welcome improvements to stubs functionality, along enhancements to header comments and examples via [pull requests](https://github.com/aristanetworks/EosSdk/pulls). You can submit bug reports and suggestions through GitHub's [issue tracker](https://github.com/aristanetworks/EosSdk/issues).

## Set up
In order to compile C++ programs, you will need a 32-bit Linux system that has the following software installed:

Component | Minimum Version
----- | ----
g++ | 4.5.1
glibc | 2.13 (libc version 6)
automake |1.14 (minimum version supported)
autoconf | 2.66
m4 | 1.4.14

These build tools are included with many distributions, including Ubuntu 12.04, Fedora Core 14, and Fedora Core 18. On Ubuntu systems, the build tools are included with `g++-multilib`, while Fedora systems use libraries from the `libgcc.i686`, `glibc-devel.i686`, and `libstdc++.i686` RPMs.

We recommend that users create a new (virtual) machine with one of these operating systems installed. Advanced users can cross-compile from a 64-bit environment to a 32-bit one, but instructions for that process are not included here.

## Creating the stubs library
Once you have a system that meets the above requirements, [download](https://github.com/aristanetworks/EosSdk/releases) the stubs tarball with the same version as the release of the `EosSdk.i686.rpm` you plan on using. Then un-tar the package:
```bash
bash# tar xzf <SDK-stubs-version>.tar.gz
```
and run the `build.sh` script, which will configure the build system and make the stub version of `libeos.so`.
```bash
bash# cd <Newly-created-untarred-SDK-stubs-folder>
bash# ./build.sh
bash# sudo make install
```
The recommended set of flags when building your code can be found in `build.sh`'s `CFLAGS` variable, and can be edited to include the compilation flags you prefer. Build output is saved in `config.log`, and will show relevant information in case of a compilation error.

#### Building the Python bindings
If you'd like to use Python, you can simply transfer your program to the switch, as the language does not require a compilation step. However, you may find it useful to generate the Python bindings locally so you can inspect the naming changes, run unit tests, or use pylint in your development environment. To do so, first install [SWIG](http://www.swig.org/) and then invoke `build.sh` with the `--enable-python` flag:
```bash
bash# ./build.sh --enable-python
bash# sudo make install
bash# python -c "import eossdk; print eossdk.version"
1.3.1
```

## Building your agent
After creating the library, you can build your agent:
```
bash# g++ -std=gnu++0x -o MyAgent MyAgent.cpp -leos
```

The `-std=gnu++0x` indicates that this should be built using the C++11 standard, and `-leos` lets the compiler know that we are linking against the `libeos.so` library we built in the previous steps. You may pass additional compilation flags to g++ in order to binaries with higher levels of optimization, debuggability, compiler warnings, etc. To see the recommended list of parameters the stubs library is built with, you can view the `CFLAGS` variable that `build.sh` uses for compilation:

```sh
CFLAGS='-Os -g -pipe -Wall -Wp,-D_FORTIFY_SOURCE=2 -fexceptions -fstack-protector --param=ssp-buffer-size=4 -Wno-unused -Wno-uninitialized -fasynchronous-unwind-tables'
CFLAGS_32B='-m32 -march=i686 -mtune=atom'
```

At this point, you have a working C++ binary and a real EOS agent! This binary can be unit tested and even run locally. Currently the stubs only have minimal functionality, though, so agents run locally will not do much. When used in conjunction with a library that lets you externally trigger events, like [GoogleMock](https://code.google.com/p/googlemock/), you can write tests that invoke any handlers you've overridden. Once you copy to this executable to a switch with the [extension installed](https://github.com/aristanetworks/EosSdk/wiki/Downloading-and-Installing-the-SDK), you can run the agent and it will link against the functional SDK implementation.

#### Linking against other libraries
You may wish to use third party libraries when writing your agent so you can externally developed code and open source projects. You can accomplish this in two ways. The first is to statically link
against the library. This is fairly straightforward: when compiling your program, set the appropriate flags to link against the library statically, which will cause the third party libraries logic to be included in the resulting binary. The second approach is dynamic linking. This requires that the external library is also available on the switch, and thus should be packaged as an extension and installed before attempting to run the agent. The only caveat is that linked libraries, just like your own agent, must be built for a 32 bit environment.