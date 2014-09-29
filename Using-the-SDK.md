# Understanding the SDK

EOS SDK comprises a set of API calls that let you directly interact with EOS. These APIs are split into different C++ header files, where each file abstracts a single switching concept. For example, `acl.h` lets you manage and configure Access Control Lists, while `eth_intf.h` exposes data for logical ethernet interfaces (including both LAGs and front-panel ports).

This document will describe the various components and idioms that the SDK uses across these modules to maintain consistency. The functional purpose of these modules can be explored in the [[capabilities of the SDK]] documentation.

## SDK Components
There are three main types of classes that you will encounter in the SDK. They are `mgr`s, which let you get and set state, `handler`s, which let you react to state changing, and `value_t` types, which provide standardized representations of internal data types.

### Managers
Manager objects allow you to observe and manipulate state in Sysdb. Each header provides one or more `_mgr` classes, usually defined at the bottom of the file, and each `_mgr` is responsible for interacting with one discrete SDK concept. As an example, let's examine [`intf.h`]()'s `intf_mgr`, a class that lets you interact with the base attributes shared by all interface objects on EOS.

To get hold of a `_mgr` object, you do not construct it directly. Instead, use the `get_xxx_mgr()` methods provided by the base `sdk` object before commencing the `main_loop`:
```cpp
eos::sdk sdk;
eos::intf_mgr * interface_mgr = sdk.get_intf_mgr()
```
The `sdk.get_intf_mgr()` call returns a pointer to the corresponding `intf_mgr` class and registers this manager as "requested". If called again, it will simply return the same pointer.

Note that this `mgr` class is not usable directly after it is grabbed. The `interface_mgr` will remain in an un-initialized state until the `on_initialized` callback is run. If you attempt to use the manager before it is initialized, a `eos::error` will be thrown, alerting you that the `mgr` is not yet usable.

The reason for this two-step initialization process is because the SDK only keeps portions of the state hierarchy that the agent will need. When you first call `get_intf_mgr`, we note that you are interested in interface state. Then, when you start the `main_loop`, we go ahead and synchronize all of the necessary state hierarchy from Sysdb. This process is described in further detail in the [[EOS architecture]] and [[agent lifecycle]] documents.



Assume we want to check if an interface is configured to be enabled. The `intf_mgr` provides the following method:
```cpp
/// Returns true if the given interface is configured to be enabled
virtual bool admin_enabled(intf_id_t) const = 0;                   
```

- how to get hold of the object. singleton
- when is it valid
-

#### Naming
set vs  is

### Handlers

### Value types


## Common SDK Idioms and paradigms
### Error handling
### Resync

