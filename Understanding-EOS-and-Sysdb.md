## An introduction to EOS's architecture
EOS is composed of a number of processes, called "agents", each performing one specific role. These processes are just regular Linux processes. Even the "ASIC drivers", which manage the hardware chips that actually process packets, are userland processes. No interesting logic is implemented in the kernel, because tampering with the kernel significantly increases the likelihood of in-kernel bugs, which are generally not very forgiving.

Now all those processes need to work in concert so that, for instance, when a port goes down, the LED for that port on the front panel gets switched off. So the "LED Driver" process needs to know whenever a port goes up or down, which is something managed by the "ASIC Driver" process.

#### But first, the wrong way to solve inter-process communication
Having one part of the system (e.g. the ASIC Driver) explicitly call another part of the system (e.g. the LED Driver) to alert it that something changed is one solution to the problem:

![](http://f.cl.ly/items/1v0v3i3h0g3v2I3o461g/SimpleInterprocess.png)

However, this quickly leads to unmaintainable spaghetti code, inconsistent APIs between the various agents, and complex dependencies regarding which agent should call which other agent under what circumstances.  Writing software this way is not only tedious and error prone, it also just doesn’t scale as the number of agents keeps increasing.

This sort of software also is much worse at fault containment. Processes that are slow or buggy cause hangs and crashes in entirely unrelated agents. For example, if the Routing agent is busy processing updates from BGP, static route updates from the CLI may be stuck in a queue waiting to be handled. If one of the processes crash, that user's configuration is lost. Attempts to fix this with more intricate message passing only intertwines the two distinct processes even further and leads to a less reliable OS; meaning a crash in process A will cause a crash in process B, and a delay in process X will cause a hang in process Y. Because switches maintain very complex state machines, the web of inter-process dependencies is dense and intertwined, and these cascading failures can completely disrupt operation of the device.

![](http://f.cl.ly/items/1d0P3p291D1O1E2R0a1n/Complex.png)

#### EOS's architecture
Enter Sysdb, a small in-memory system that’s somewhat like a database, or a file system, or a message bus, depending on how you see it. All the state that needs to be acted on by agents is stored in Sysdb, and each agent materializes a view of a subset of Sysdb that is relevant to its activities. For instance, the LED Driver cares about the status of the ports, but doesn’t care about the routing table, therefore it loads only the portion of the state hierarchy that contains the interface statuses.

![](http://f.cl.ly/items/0E2s3q3Z2K1d2B3Q2Y21/SysdbState.png)

The goal of Sysdb is to synchronize state across the different agents. So for instance when the ASIC Driver updates its state regarding an interface going down, that update would be reflected in Sysdb, and then from there on that update would propagate down to all the other agents that care about interface statuses, such as is the case for the LED Driver. Upon receiving the state update, the LED Driver would get a chance to react to the fact that the interface went down, so it can switch off the LED in a timely fashion.

![](http://f.cl.ly/items/2e023P0N0M1r1v1Q2v21/Simple%20agent%20diagram.png)

State update notifications are thus propagated across the system in an eventually consistent fashion, meaning that when one agent updates its own data, the rest of the system will get the memo “eventually” (within a certain bound of time) and ultimately everybody should converge and be on the same page.

![](http://f.cl.ly/items/2A2f0C272X1Z3H161D0a/EOS%20(4).png)

This state update notification mechanism is at the heart of all the software we write, because all of the interesting “business logic” happens as a side effect of some piece of state changing. The LED Driver switches the LED off as a result of handling a state update notifying it that the port went down, not because anything else in the system otherwise called or poked the LED Driver in any explicit way. In other words, **the state _is_ the API**. Everything happens as a side effect of state changing.

Storing all the state in Sysdb also brings in another significant advantage: when an agent crashes or otherwise restarts, most of its state is preserved, by virtue of being in Sysdb. When the agent starts up again, it will reconnect to Sysdb, and retrieve its state however it was left in Sysdb before restarting. Additionally this restart is completely invisible to any other agent, since no two agents communicate directly. This means that agent crashes are significantly less severe, and that the software encoding the agent's logic can be seamlessly updated with no downtime.

_Now that you have a better understanding of EOS's architecture, go ahead and read about [[an EOS SDK agent's lifecycle|Using-the-SDK]]_