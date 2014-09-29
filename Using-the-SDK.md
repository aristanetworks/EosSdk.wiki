# Understanding the SDK

EOS SDK comprises a set of API calls that let you directly interact with EOS. These APIs are split into different C++ header files, where each file abstracts a single switching concept. For example, `acl.h` lets you manage and configure Access Control Lists, while `eth_intf.h` exposes data for logical ethernet interfaces (including both LAGs and front-panel ports).

This document will describe the various components and idioms that the SDK uses across these modules to maintain consistency. The functional purpose of these modules can be explored in the [[capabilities of the SDK]] documentation.

## SDK Components
There are three main types of classes that you will encounter in the SDK. They are `mgr`s, which let you get and set state, `handler`s, which let you react to state changing, and `value_t` types, which provide standardized representations of internal data types.

### Managers
Manager objects allow you to observe and manipulate state in Sysdb. Each header provides one or more `_mgr` classes, usually defined at the bottom of the file, and each `_mgr` is responsible for interacting with one discrete SDK concept. As an example, let's examine [`intf.h`]()'s `intf_mgr`, a class that lets you interact with the base attributes shared by all interface objects on EOS. 



- how to get hold of the object. singleton
- when is it valid
-

#### Naming
set vs  is

### Handlers

### Value types


## Common SDK Idioms and paradigms

