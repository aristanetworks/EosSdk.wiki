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

The reason for this two-step initialization process is because the SDK only keeps portions of the state hierarchy that the agent will need. When you first call `get_intf_mgr`, we note that you are interested in interface state. Then, when you start the `main_loop`, the SDK is able to synchronize all of the necessary state hierarchy from Sysdb and register for future state updates. This process is described in further detail in the [[EOS architecture]] and [[agent lifecycle]] documents.

Once the manager is initialized, you are able to call its various methods. As an example, assume your agent needs to check if an interface is configured to be enabled. The `intf_mgr` provides the following method:
```cpp
/// Returns true if the given interface is configured to be enabled
virtual bool admin_enabled(intf_id_t) const = 0;                   
```
As the comment describes, this `const` method retrieves the "enabled" state of the interface, and can be used as follows:
```cpp
eos::intf_id_t et1("Ethernet1");
bool enabled = interface_mgr->admin_enabled(et1);
if (enabled) {
   printf("Ethernet1 is enabled!");
} else {
   printf("Ethernet1 is disabled :(");
}
```
Note that this method, like all SDK "getter" methods pulls data from the its local copy of the state hierarchy, and never block.

Managers often provide "setter" methods to change state in Sysdb, too. For example, if you wish to administratively disable an interface, you use `intf_mgr`'s `admin_enabled_is` method:
```cpp
/// Configures the enabled status of the interface 
virtual void admin_enabled_is(intf_id_t, bool) = 0;
```
And call it as follows:
```cpp
interface_mgr->admin_enabled_is(et1, false);
```
This invocation updates your agent's local state and immediately returns to your program. When your agent eventually yields control to the event loop, the updated state is serialized to Sysdb, where it will then be pushed to all other agents.

*A note on naming conventions:* "getter" methods are named directly after the data they are accessing—so `xxx()` implies a method that will return the `xxx` data. Setters are usually suffixed with `_is`, though if the setter is applied to a member of a collection, it is suffixed with `_set`. Thus, `xxx_is("new value")` will set `xxx` to `"new value"`, while `xxx_set("some key", "new value")` will insert `"new value"` in the `xxx` collection, indexed by `"some key"`.

Managers commonly expose a number of other functions, like `exists()` to check if a member exists in a collection, or `xxx_iter()` to get an iterator object that can trace over each member of a collection. Other standard functions are described [[below|#common-sdk-idioms-and-paradigms]].

### Handlers


### Value types


## Common SDK Idioms and paradigms
### Error handling
### Resync

