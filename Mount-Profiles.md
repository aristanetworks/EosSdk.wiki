## Introduction
Starting with EOS release 4.16.0, any EosSdk application must be started via ProcMgr and have a "Sysdb Mount Profile" (pending resolution of legal case). The "daemon" cli command has always started the application via ProcMgr behind the scenes, but one-shot applications (not daemons, just an app that does a job and then exits) has traditionally been run from bash. Such a one-shot application will now fail to start correctly. We plan on adding a cli command for interactively starting such an application (pending legal review); for now you need to start those via the daemon cli command as well (output will be in log file at /var/log/agents/daemon-name).

An application can no longer dynamically request Sysdb to mount specific paths. As a result, unless an application has a "Sysdb Mount Profile" file describing its needs, all paths possibly needed by an EosSdk application will be brute-force mounted. To prevent such brute-force mounting, an application can provide its own profile, which will be more efficient / resource friendly. These profiles, and how to create/use them is described next.

## Sysdb Mount Profiles

The sysdb profile of an app is a file in directory /usr/lib/SysdbMountProfiles that tells Sysdb what to mount. 
In this profile, you will need an entry for each "manager" the EosSdk application uses. You should name the profile after the binary. The best way is to simply copy/edit the default/brute-force profile for EosSdk applications (called EosSdkAll) and remove the unrequired entries, illustrated below from a switch running 4.16.0.
```
myEosBox#bash
Arista Networks EOS shell
[admin@myEosBox ~]$ sudo su
bash-4.1# thisAgent=someAgentName ; # change “someAgentName” to your agent name
bash-4.1# scp somebody@someServer:/home/somebody/testAgent /usr/bin/$thisAgent
bash-4.1# cat /usr/lib/SysdbMountProfiles/EosSdkAll | sed "s/^agentName.*/agentName=$thisAgent/" > /usr/lib/SysdbMountProfiles/$thisAgent
bash-4.1# cat /usr/lib/SysdbMountProfiles/$thisAgent
agentName=someAgentName
Include: EosSdk_acl.include            ; # list of all eossdk managers to date
Include: EosSdk_agent.include   
Include: EosSdk_class_map.include
Include: EosSdk_decap_group.include
Include: EosSdk_directflow.include
Include: EosSdk_eth_intf.include
Include: EosSdk_eth_lag_intf.include
Include: EosSdk_eth_phy_intf.include
Include: EosSdk_fib.include
Include: EosSdk_hardware_table.include
Include: EosSdk_intf.include
Include: EosSdk_IntfMgrHelper.include
Include: EosSdk_ip_intf.include
Include: EosSdk_ip_route.include
Include: EosSdk_lldp.include
Include: EosSdk_mac_table.include
Include: EosSdk_mlag.include
Include: EosSdk_mpls_route.include
Include: EosSdk_neighbor_table.include
Include: EosSdk_nexthop_group.include
Include: EosSdk_policy_map.include
Include: EosSdk_subintf.include
Include: EosSdk_system.include
Include: EosSdk_vrf.include
Include: EosSdk_GOpenFlow.include

bash-4.1# sed '/decap_group\|directflow\|class_map\|acl/d' -i /usr/lib/SysdbMountProfiles/$thisAgent  ; # change “decap_group” etc to managers your app does not need.
```
That is, you use /usr/lib/SysdbMountProfiles/EosSdkAll as a template, then start cutting (if you do look at the first line of the template, don't be hang up on the -agentString part -- remove it, like done in the example above).

## Auto-generating the Sysdb Profile:
Starting with EOS 4.17.0, you can run your EosSdk application with an option to have it print the required profiles, then exit (use /dev/fd/1 to print to the screen). This does not work for event-loop based applications, or in a stubbed environment until EOS release 4.17.2.
```
> EOS_PRINT_PROFILES_AND_EXIT=./RibToFibProfiler.mp /bld/RibToFibProfiler
> cat ./RibToFibProfiler.mp
agentName:RibToFibProfiler
Include: EosSdk_fib.include
Include: EosSdk_ip_route.include
Include: EosSdk_agent.include
Include: EosSdk_timeout.include
Include: EosSdk_fib.include
Include: EosSdk_agent.include
```
## Limitation of Custom Sysdb Profiles

Until release 4.17.3, a custom sysdb profile could not be dynamically added to sysdb, so after installing the extension, making the extension persistent and saving config, the system either needs to be rebooted or warm-started like so:
```
mySwitch> enable
mySwitch# bash sudo nohup service ProcMgr restart &
```
Example usage:
```
ol398(config)# bash
Arista Networks EOS shell
[admin@ol398 ~]$ scp user@machine:/home/user/HelloWorld.i686.rpm /tmp
[admin@ol398 ~]$ exit
ol398(config)# copy file:/tmp/HelloWorld.i686.rpm extension:
ol398(config)# copy installed-extensions boot-extensions
ol398(config)# bash cat /usr/lib/SysdbMountProfiles/HelloWorld
agentName:HelloWorld
Include: EosSdk_agent.include    # HelloWorld only uses one manager, the agent_mgr.
ol398(config)# daemon HelloWorld
ol398(config-daemon-HelloWorld)# exe /usr/bin/HelloWorld
ol398(config-daemon-HelloWorld)# no shut
ol398(config-daemon-HelloWorld)# bash cat /var/log/agents/HelloWorld-*
===== Output from /usr/bin/HelloWorld [] (PID=6215) started Apr 27 12:38:44.706622 ===
[AtimeLog] Initially use TA
2016-04-27 12:38:46.311448 Using external Socket tbl://sysdb/+n
2016-04-27 12:38:46.311729 Using externally set fd: 10
waiting for connection to Sysdb ......................    # dot.dot.dot: not starting up right
ol398(config-daemon-HelloWorld)# show daemon
Process: HelloWorld (running)
No configuration options stored.

No status data stored.   # no status: not really running yet

ol398(config-daemon-HelloWorld)# copy run start
Copy completed successfully.

ol398# bash sudo nohup service ProcMgr restart &
Connection to ol398 closed.
> for i in {1..60}; do timeout 10 a4 ssh admin@ol398 "show daemon" 2>/dev/null; done
ol398# show daemon
Agent: HelloWorld (running)
No configuration options stored.

Status:
Data           Value
-------------- ---------------------------
greeting       Welcome! What is your name?      # we have status: agent is now running fine

ol398#
```