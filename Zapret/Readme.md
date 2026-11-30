# Zapret

Configuration and setup guide for Zapret.

## Setup

Download the ZIP archive from the [official repository](https://github.com/Flowseal/zapret-discord-youtube), extract it, and rename the extracted folder to `Zapret`.

Move the folder to `C:\Program Files`, so the final path is:

`C:\Program Files\Zapret`

Next, place [this list](Zapret/list-general-user.txt) into the `lists` folder.

Run `service.bat` and select the following options in order:

1. Update IPSet List
2. Update Hosts File
3. Run Tests

Once the tests are complete, Zapret will indicate which strategy works best with your ISP.

Finally, select `1. Install service` and choose the strategy that performed best during testing.

## Shortcut & Background launch

To make Zapret easier to access, you can add a shortcut to the Start Menu and configure it to launch without displaying a UAC confirmation every time.

#### Create a Shortcut

1. Press Win + R and enter `shell:programs`.
2. Create or copy a shortcut to service.bat into the opened folder.
3. Rename the shortcut to Zapret.

You can now find Zapret by searching for it in the Start Menu. Also you can pin it.

I put into folder [icon](<Zapret.ico>) that i generated in ChatGPT, so you can set it for this shortcut, to not be just blank `.bat` file.

#### Configure Task Scheduler

To launch Zapret with administrator privileges without displaying a UAC prompt every time, you can create a scheduled task.

1. Open Task Scheduler.
2. Select Create Task.
3. Set the task name to Zapret.
4. Under the General tab, enable Run with highest privileges.
5. Under the Actions tab, select New and configure:
    - Program/script: `C:\Windows\System32\cmd.exe`
    - Add arguments: `/c "C:\Program Files\Zapret\service.bat"`
    - Start in: `C:\Program Files\Zapret`
6. Save the task.

#### Configure a Shortcut for the Scheduled Task

In shortcut that you created before you can change object to run.
Put there task that we created:

`C:\Windows\System32\schtasks.exe /run /tn "Zapret"`

## VPN Patch

If you use a VPN, you should apply this patch to all strategies. Otherwise, `winws.exe` may attempt to process traffic from your VPN's TUN interface, which can interfere with your VPN connection.

Place the [patch script](<patch VPN.bat>) in `C:\Program Files\Zapret`.

Open **CMD** and run:

`route print`

Find the network interface ID corresponding to your physical network adapter. For example, the output may look like this:

```text
Interface List
  5...........................Happ Tunnel
 15...02 50 83 a9 c7 82 ......Famatech Radmin VPN Ethernet Adapter
 19...d8 5e d3 a9 45 2d ......Realtek Gaming 2.5GbE Family Controller
 14...8c 68 8b 60 6d 5b ......Bluetooth Device (Personal Area Network)
  1...........................Software Loopback Interface 1
 11...00 00 00 00 00 00 00 e0 Microsoft Teredo Tunneling Adapter
```

In this example, the physical network adapter has interface ID `19`.

Run the patch script from the Zapret folder, enter your interface ID when prompted, and the script will automatically apply the `--wf-iface` parameter to all available strategies.
