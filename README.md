## Dell DW XXXX (Foxconn, Qualcomm) FCC Unlocking (Windows)

Quick tips for anyone who is trying to get one of these m.2 PCIe WWAN cards to work in their computer.
I understand that I may be one of the few who actually uses a WWAN card in their laptop. Most people use these things for DIY cellular home internet.

### Backstory
I had installed a Quectel RM520N-GL(AP) in my old laptop, a Dell Precision 7750.
It didn't complain about it not being the OEM card and it worked perfectly. 
I had that laptop for several years and it had taken a substantial amount of abuse 
(including falling off the hood of a car and directly onto the top lid!) 
That laptop still works fine but it's pretty ugly. I decided to upgrade
to a Precision 7680 under the assumption I'd be able to throw some antennas in the lid and put my Quectel modem in there.

Long story short, the Quectel modem didn't show up in Linux nor Windows, although it was recognised by the BIOS.
Unfortunately I had to buy a Dell branded DW card. I bought a DW5932e-eSIM
(which is actually for a slightly newer set of Dell laptops) 
thinking it would just work. The drivers installed fine and the device shows up,
but it would just show "No Service". After some reading it occurred to me that 
there's some sort of special handshake that the driver is supposed to do to perform an "FCC unlock". This unlock
must occur after every cold power cycle of the modem, so it needs to run on startup, it's not a one-time thing you can do.

### FCC Unlocking
When you install the Dell driver package, it installs a service called "SIMService.exe" that gets added to services.msc and runs at startup.
It checks your machine's "SKU" code and if it matches one of the hardcoded values, it will send the magic unlcok command to the modem.
If your SKU doesn't match, it will just leave a message in the log and not do anything:

```
2026/12/12 16:28:47:499 Start to EnableRadion
2026/12/12 16:28:47:499 readSystemSKU, 2729: SYStem SKU value is : 0C41
2026/12/12 16:28:47:499 CServiceMain::EnableRadio, 4139: System SKU is not match, no need unlock fcc lock.
```

### Determining the System SKU
So I was under the impression that the program did some special poking around the SMBIOS and that it would be difficult
to spoof your system's SKU, so I took it to BinaryNinja to do a little bit of static analysis. The answer became pretty clear almost immediately.
It doesn't do anything remotely special at all, all it does is read a Registry key that's automatically populated on every boot. The only question left was "What System SKU do I need to use?"

![BinaryNinja](research/SIM%20Service%20BN.PNG)

### CatalogPC.xml
This file is provided by Dell and contains all of the information you need. All you need to do is Ctrl+F for the exact laptop model that the modem was originally available for. You'll find the 4-character SKU near the results.
[Click for the XML (it's in this repo at research/CatalogPC.xml)](research/CatalogPC.xml)

```xml
<Model systemID="0CD9">
    <Display lang="en"><![CDATA[Dell-Pro-Rugged-14-RB14250]]></Display>
</Model>
```

There you go, the "systemId" is what you're looking for. You can just edit the `SystemSKU.reg` file with the correct SKU, then integrate it with my `startup_fix.bat` to apply the reg file. You'll need to use Task Scheduler to schedule this to run on every start up.

### Task Scheduler

![General](img/TS1.PNG)
![Triggers](img/TS2.PNG)
![Actions](img/TS3.PNG)
![Conditions](img/TS4.PNG)

```
2026/12/12 17:03:13:628 readSystemSKU, 2729: SYStem SKU value is : 0CD9
2026/12/12 17:03:13:628 FCCUnlockCheck, 4390: The system sku is match, turn on fcc lock.
2026/12/12 17:03:13:671 CServiceMain::EnableRadio, 4108: Fcc lock state is enable, need to unlock fcc.
```

Success!

### A note on the Precision 7680 and modern laptops in general
Dell used to always install WWAN antennas in their laptops even if you didn't option it with WWAN, however that doesn't seem to be the case anymore.
The laptop had no WWAN antennas, I had to install my own, 
I transferred the old ones over from the 7750, 
but I damaged one of the coaxial connectors by accident. 
When I bought my new Dell modem, it came with four generic adhesive antennas.
I installed them in the lid but it occurred to me that there's no longer a plastic RF window on these laptops, 
the lid is aluminium, so the RSRP is pretty rough and the SINR can get pretty rough, 
especially on anything below 2500 MHz. It's a bit disappointing. I really want to like this laptop but I'm missing my 7750.

Moral of the story: Know what you're buying if you're buying a modern laptop
with any intention to add hardware after purchase. If you're looking for a WWAN laptop,
it's always better to buy directly from the manufacturer an option it with WWAN, although
the price gets pretty steep for these higher end work laptops. I paid CA\$1500 for my 7680 used, but this laptop new optioned with WWAN
would've been over CA\$4,000.

Thanks for coming to my TED talk I hope this info helps you.