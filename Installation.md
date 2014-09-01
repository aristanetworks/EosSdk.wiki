# Installing EOS SDK on your switch
## Introduction
Unlike traditional features, EOS SDK is distributed as an independent RPM that is installed on EOS as an extension. This separate release process allows us to rapidly introduce new features to the SDK, without requiring you to reboot your switches or upgrade EOS versions. This page will guide you through installing the RPM to either a physical switch or a vEOS instance.

## Installation instructions
First, download the EosSdk.i686.rpm from the Arista downloads portal. Next, copy the RPM to either the switch (or, alternatively, to the vEOS virtual machine). This can be accomplished with a standard `scp` call from the download server, or by using `copy` CLI command on your switch.
