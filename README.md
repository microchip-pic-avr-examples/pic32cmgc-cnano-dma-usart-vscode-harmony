<!-- Please do not change this html logo with link -->
<a target="_blank" href="https://www.microchip.com/" id="top-of-page">
   <picture>
      <source media="(prefers-color-scheme: light)" srcset="images/mchp_logo_light.png" width="350">
      <source media="(prefers-color-scheme: dark)" srcset="images/mchp_logo_dark.png" width="350">
      <img alt="Microchip Technologies Inc." src="https://www.microchip.com/content/experience-fragments/mchp/en_us/site/header/master/_jcr_content/root/responsivegrid/header/logo.coreimg.100.300.png/1605828081463/microchip.png">
   </picture>
</a>

# Peripheral to Memory Data Transfer Using the Direct Memory Access Controller (DMAC) for PIC32CM GC Devices

This example project uses the PIC32CM GC00 Curiosity Nano + Touch Board to show how to configure the Direct Memory Access (DMA) to perform a data transfer from a source memory location to a peripheral register and vice versa. The application echoes back every ten characters typed on the terminal using DMA Channel 1 to directly send Universal Synchronous/Asynchronous Receiver/Transmitter (USART) received data to a receive buffer and quickly turning around to use DMA Channel 0 to send data from the receive buffer back to the USART Data register for retransmission.

## Related Documentation

- [PIC32CM GC Product Page](https://www.microchip.com/en-us/products/microcontrollers/32-bit-mcus/pic32-sam/pic32cm-gc?utm_source=GitHub&utm_medium=TextLink&utm_campaign=MCU8_PIC32CM-GC00&utm_content=pic32cmgc-cnano-dma-usart-vscode-harmony-github&utm_bu=MCU08)

## Software Used

- [Visual Studio Code® (VS Code®) v1.142](https://code.visualstudio.com/Download) or newer
- [MPLAB® Tools for VS Code® Extension Pack v1.2.8](https://www.microchip.com/en-us/tools-resources/develop/mplab-tools-vs-code?utm_source=GitHub&utm_medium=TextLink&utm_campaign=MCU8_PIC32CM-GC00&utm_content=pic32cmgc-cnano-dma-usart-vscode-harmony-github&utm_bu=MCU08) or newer
- [MPLAB® Data Visualizer](https://www.microchip.com/en-us/tools-resources/debug/mplab-data-visualizer?utm_source=GitHub&utm_medium=TextLink&utm_campaign=MCU8_PIC32CM-GC00&utm_content=pic32cmgc-cnano-dma-usart-vscode-harmony-github&utm_bu=MCU08)
- [MPLAB® XC32 v6.00](https://www.microchip.com/en-us/tools-resources/develop/mplab-xc-compilers/xc32?utm_source=GitHub&utm_medium=TextLink&utm_campaign=MCU8_PIC32CM-GC00&utm_content=pic32cmgc-cnano-dma-usart-vscode-harmony-github&utm_bu=MCU08) or newer
- [Microchip PIC32CM-GC00 Series Device Support v1.0.27](https://packs.download.microchip.com/#collapse-Microchip-PIC32CM-GC00-DFP-pdsc) or newer

## Hardware Used

- [PIC32CM GC00 Curiosity Nano + Touch Evaluation Kit](https://www.microchip.com/en-us/development-tool/ev23z30a?utm_source=GitHub&utm_medium=TextLink&utm_campaign=MCU8_PIC32CM-GC00&utm_content=pic32cmgc-cnano-dma-usart-vscode-harmony-github&utm_bu=MCU08)

   <img src="images/EV23Z30A.png" alt="Curiosity Nano Development Board" width="400">

- USB Type-C® cable

## Operation

### DMA Transfer Triggers and Actions

A data transfer through a DMA channel can be started only when a DMA transfer request is detected, and the DMA channel has been granted access to the DMA. A transfer request can be triggered from software, from a peripheral, or from an event. There are dedicated Trigger Source selections for each peripheral, configured through the DMA Channel Control B register Trigger Source Select bits (`CHCTRLB.TRIGSRC`). In the [DMA Memory Transfer example](https://github.com/microchip-pic-avr-examples/pic32cmgc-cnano-dma-memory-vscode-harmony.git), the data transfer was configured to be triggered by the software. So, calling the `DMAC_ChannelTransfer` function triggers a DMA transfer request. For this example, transfer activity in DMAC Channels 0 and 1 are triggered by transmit and receive operations of the Serial Communication (SERCOM) USART peripheral, respectively. In this case, when the `DMAC_ChannelTransfer` function is called, the DMA transfer request is not started until a trigger is received.

A trigger action is what the DMAC executes when a trigger is received. By default, a trigger generates a request for a block transfer operation, but the trigger actions can be configured to generate a request for a beat transfer or a full transaction. If a single descriptor is defined for a channel, the channel is automatically disabled when a block transfer has been completed. 

The DMA configuration for this example can be seen [here](#dma-configuration).

### Requesting a Transfer From a Memory Location to a Peripheral Register

A data transfer from a memory location to a peripheral register is requested on a given DMA channel by calling the `DMAC_ChannelTransfer` function with the address of the memory location as the source, the peripheral register as the destination, and the size of the data to be transferred as the block size. For this example, using the SERCOM USART, data is transferred from a message buffer (`messageStart`) to the SERCOM USART Data register (USART.SERCOM_DATA) to be sent to the terminal. The transfer is requested as follows:
```c
DMAC_ChannelTransfer(channel: DMAC_CHANNEL_0, srcAddr: &messageStart, destAddr: (const void *)&SERCOM2_REGS->USART.SERCOM_DATA, blockSize: sizeof(messageStart));
```
Since the trigger action is configured to generate a beat transfer per request and there is only one transfer descriptor, the transaction is completed only after the whole block has been transferred. Also, note that the Destination Address mode is fixed, while the Source Address mode is incrementing, meaning that every beat transfer is one character of the message (8-bit) and it goes to a fixed address, which is the SERCOM USART Data register for this example.

### Requesting a Transfer From a Peripheral Register to a Memory Location

A data transfer from a peripheral register to a memory location is requested on a given DMA channel by calling the `DMAC_ChannelTransfer` function with the peripheral register as the source, the address of the memory location as the destination, and the size of the data to be transferred as the block size. For this example using the SERCOM USART, data received from the terminal by the SERCOM USART Data register (USART.SERCOM_DATA) is transferred to a receive buffer (`receiveBuffer`). The transfer is requested as follows and is only triggered when data is received by the USART.
```c
DMAC_ChannelTransfer(channel DMAC_CHANNEL_1, (const void *)&SERCOM2_REGS->USART.SERCOM_DATA, &receiveBuffer, sizeof(receiveBuffer));
```
Similarly, the trigger action is configured to generate a beat transfer per request and there is only one transfer descriptor, so the transaction is completed only after the whole block has been transferred. Note that this time, the Destination Address mode is the one being incremented to store a new character in the array, while the Source Address mode is fixed, meaning it only comes from the same data address, which is the SERCOM USART Data register for this example.

**Figure 1.** DMAC Peripheral to Memory Data Transfer Flowchart

![DMAC Operation Flowchart](images/DMACUSARTFlowchart.png)

## Running the Example Project

1. Connect the USB Type-C Debugger Connector of the PIC32CM GC00 Curiosity Nano board to a PC using a USB Type-C cable.
2. If they are not already in the system, download and install the latest version of VS Code and the MPLAB Tools for VS Code extension.
3. If it is not already in the system, download and install the XC32 C-Compiler v6.00 or newer.
4. Clone or download this project from GitHub to your local machine.
5. If downloaded as a `.zip` file, extract the files to a location as close as possible to the root directory (e.g., C:/) before moving to the next step.
6. In VS Code, go to _File>Open Folder_. Navigate to the location where the project was extracted and select the `pic32cmgc-cnano-dma-usart-vscode-harmony` folder. Click the **Select folder** button to open the project. The MPLAB extension will automatically detect it as an MPLAB project.

    **Figure 2.** Opening the VS Code® Project

    ![Open Project Window](images/OpenProject.png)

7. Press CTRL+Shift+P to open the command palette. Type "MPLAB CMake: Clean and build" and select it. Choose the default configuration for building the project.

   **Figure 3.** Clean and Build Command

   ![Clean and Build](images/CleanAndBuild.png)

   Wait for the build to finish. Verify that the terminal displays the message "CMake Build successful. (exit code 0)".

   **Figure 4.** Build Successful

   ![Build Successful](images/BuildSuccessful.png)

8. Press CTRL+Shift+P again. Type "MPLAB: Program device" and select it.

   **Figure 5.** Program Device Command

   ![Program Device](images/ProgramDevice.png)

9. Verify that the program is running (see figure below).

    **Figure 6.** Program Complete

    ![Program Complete](images/ProgrammingComplete.png)

10. To view the output, launch MPLAB Data Visualizer by pressing CTRL+Shift+P and typing `MPLAB: Data Visualizer` in the VS Code command palette.

11. In MPLAB Data Visualizer, find the serial COM port for the PIC32CM GC00 Curiosity Nano board. It is listed under the PIC32CM GC00 Curiosity Nano + Touch dropdown, as shown in the figure below. Click the gear icon to check that the serial port settings match the SERCOM USART settings from the [SERCOM USART Configuration](#sercom-usart-configuration) section. Click the **Display as text in the terminal** button to view the terminal output. It will show the demo banner and the instructions for the demo.

    **Figure 7.** Location of Display as Text Button

    ![Display as text button](images/DisplayTerminal.png)

    **Figure 8.** Initial State While Waiting for Typed Characters

    ![Initial state](images/DMAUSARTInit.png)

12. Follow the application instructions and type ten characters. The terminal will then echo back the typed characters in order. LED0 will be toggled after every successful echo.

    **Figure 9.** Final State of Demo

    ![Final State](images/DMAUSARTFinal.png)

13. <a id="mplab-kit-information"></a>*(Optional)* To look up the details behind the settings used in this example, such as pin assignments and clock configuration, open the **MPLAB: Kit Information** tab by selecting the PIC32CM GC00 Curiosity Nano + Touch kit in the MPLAB view of the VS Code side bar.

    **Figure 10.** MPLAB® Tools

    ![Kit Information](images/KitViewer.png)

    **Figure 11.** MPLAB® Kit Information

    <img src="images/KitViewerTab.png" alt="Kit Information" width="600">

## MPLAB® Code Configurator (MCC) Project Configuration

This example project is preconfigured to work out-of-the-box. To view or verify the configuration of the individual components of the application, the example project can be opened by launching MCC and opening the MCC configuration.

**Figure 12.** Project Components

![Project graph](images/ProjectGraph.png)

<a name="dma-configuration"></a>

### DMA Configuration

Open the DMA Configurator tool from the Plugins section in the **Project Graph** tab to verify that the DMA is configured as below.

**Figure 13.** DMA Channel 0 Configuration

![DMA Channel 0 Configuration](images/DMAC0Config.png)

**Figure 14.** DMA Channel 1 Configuration

![DMA Channel 1 Configuration](images/DMAC1Config.png)

<a name="sercom-usart-configuration"></a>

### SERCOM USART Configuration

In the **Project Graph** tab, click the SERCOM2 block to open the SERCOM2 USART Configuration window and verify that the SERCOM is configured as below.

**Figure 15.** SERCOM USART Configuration

![SERCOM USART Configuration](images/SERCOMConfig.png)

### Pin Configuration

Open the Pin Configurator tool from the Plugins section in the **Project Graph** tab to verify that the following pins are configured as expected in the Pin Settings table.

**Table 1.** PIC32CM GC00 Curiosity Nano Board Pin Configuration

| Pin Number | Pin ID | Custom Name | Function         | Direction | Latch | Pull Up  |
| ---------- | ------ | ----------- | ---------------- | --------- | ----- | -------- |
| 29         | PC04   | USART_TX    | SERCOM2_PAD0     | N/A       | N/A   | Disabled |
| 43         | PD06   | USART_RX    | SERCOM2_PAD1     | N/A       | N/A   | Disabled |
| 44         | PD07   | LED0        | GPIO             | Out       | Low   | Disabled |

For the pin allocations of the board, refer to the Kit Pinout Viewer or the [Kit User Guide](https://ww1.microchip.com/downloads/aemDocuments/documents/DEV/ProductDocuments/UserGuides/PIC32CM-GC00-Curiosity-Nano-Touch-DS50004123.pdf), both of which can be opened from the **MPLAB: Kit Information** tab (see [Step 13](#mplab-kit-information)).

## Application Source Code

The application source code is located in the `main.c` file.

### Include Headers and Global Variables
```c
#include <stddef.h>                     // Defines NULL
#include <stdbool.h>                    // Defines true
#include <stdlib.h>                     // Defines EXIT_FAILURE
#include "definitions.h"                // SYS function prototypes

#define RX_BUFFER_SIZE 10

char messageStart[] = "-----------------------------------------------------------------\r\n\
\t    DMAC Peripheral to Memory Transfer Demo \t\t\r\n\
-----------------------------------------------------------------\r\n\
Type a buffer of 10 characters and observe it echo back using DMA. \r\n\
The LED toggles each time the buffer is echoed \r\n\
-----------------------------------------------------------------\r\n";
char receiveBuffer[RX_BUFFER_SIZE] = {};
char echoBuffer[RX_BUFFER_SIZE+2] = {};

        
static volatile bool writeStatus = false;
static volatile bool readStatus = false;
```

### `Main()` Application Code

```c
int main ( void )
{
    /* Initialize all modules */
    SYS_Initialize ( NULL );
    DMAC_ChannelCallbackRegister(DMAC_CHANNEL_0, TransmitCompleteCallback,0);
    DMAC_ChannelCallbackRegister(DMAC_CHANNEL_1, ReceiveCompleteCallback,0);
    DMAC_ChannelTransfer(DMAC_CHANNEL_0, &messageStart, (const void *)&SERCOM2_REGS->USART.SERCOM_DATA, sizeof(messageStart));
            
    while ( true )
    {
        /* Maintain state machines of all polled MPLAB Harmony modules. */
        SYS_Tasks ( );
        if(readStatus == true)
        {
            /* Echo back received buffer and Toggle LED */
            readStatus = false;

            memcpy(echoBuffer, receiveBuffer,sizeof(receiveBuffer));
            echoBuffer[sizeof(receiveBuffer)]='\r';
            echoBuffer[sizeof(receiveBuffer)+1]='\n';


            DMAC_ChannelTransfer(DMAC_CHANNEL_0, &echoBuffer, (const void *)&SERCOM2_REGS->USART.SERCOM_DATA, sizeof(echoBuffer));
            LED0_Toggle();
        }
        else if(writeStatus == true)
        {
            /* Submit buffer to read user data */
            writeStatus = false;
            DMAC_ChannelTransfer(DMAC_CHANNEL_1, (const void *)&SERCOM2_REGS->USART.SERCOM_DATA, &receiveBuffer, sizeof(receiveBuffer));            
        }
        else
        {
            /* Repeat the loop */
            ;
        }        
    }

    /* Execution should not come here during normal operation */

    return ( EXIT_FAILURE );
}
```
### DMA Interrupt Handler Code

```c
static void TransmitCompleteCallback(DMAC_TRANSFER_EVENT event, uintptr_t contextHandle)
{
    writeStatus = true;    
}

static void ReceiveCompleteCallback(DMAC_TRANSFER_EVENT event, uintptr_t contextHandle)
{
    readStatus = true;    
}
```

## Conclusion

The DMAC peripheral optimizes system performance by directly moving data between memory locations without CPU intervention. It enables moving data from a memory location to a peripheral register and vice versa. Additionally, being able to trigger data transfers with peripheral operations and other events, add another dimension of versatility to what the DMAC brings to application and system design. The flexibility and ease of configuring the peripheral with MCC Harmony make it a handy tool in making sure any program runs as smoothly and as efficiently as possible in the least amount of time.

## Related Projects

For more ways to use the DMAC peripheral, check out the other DMAC example projects:
- [Memory Data Transfer Using the Direct Memory Access Controller (DMAC) for PIC32CM GC Devices](https://github.com/microchip-pic-avr-examples/pic32cmgc-cnano-dma-memory-vscode-harmony.git)
- [Data Integrity Validation Using the CRC Engine of the Direct Memory Access Controller (DMAC) for PIC32CM GC Devices](https://github.com/microchip-pic-avr-examples/pic32cmgc-cnano-dma-crc-vscode-harmony.git)