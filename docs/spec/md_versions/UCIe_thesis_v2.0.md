# Implementation and Verification of UCIe 2.0 Logical PHY Layer

> **[IMAGE DESCRIPTION: Cover Page Logos]**
> - **Top Left:** UCIe™ (Universal Chiplet Interconnect Express) logo featuring interlocking green and blue geometric square loops.
> - **Top Right:** Official circular seal of the Faculty of Engineering, Cairo University (كلية الهندسة - جامعة القاهرة), featuring Arabic calligraphy, a central gear emblem, and the text "FOUNDED IN 1816" / "تأسست عام ١٨١٦".

**Submitted to:**  
The Department of Electronics and Communications  
Faculty of Engineering, Cairo University  
in Partial Fulfillment of the Requirements for The Degree of Bachelor of Science in Electronics and Electrical Communications Engineering

**Submitted by:**
- Ahmed Abdelraouf
- Habibat-Alrahman Ashraf
- Mohammed Ehab
- Philopateer Awny
- Shaza Adnan
- Yomna Omar

**Under Supervision of:** Dr. Ibrahim Qamar  
**Technically Sponsored by:** SIEMENS  
**Date:** June 2025

---

## Acknowledgment

The successful completion of this graduation project and the delivery of its final report would not have been possible without the generous support and technical guidance of several individuals. We are truly grateful for the assistance we received throughout this academic year. The outcomes we were able to achieve are a direct reflection of the mentorship, encouragement, and shared expertise that supported us along the way.

We would like to express our heartfelt appreciation to our academic supervisor and mentor, Prof. Dr. Ibrahim Qamar, for his consistent support, timely guidance, and constructive feedback. His close follow-up and encouragement provided the foundation we needed to navigate both the challenges and milestones of this project.

We would like to extend our appreciation to Eng. Ahmed Khedr, Siemens team leader, for his early guidance and support in helping us set a strong foundation for the project.

We would also like to thank our project sponsors Eng. Peter Eskander, Eng. Salma Ali, Eng. Mahmoud Ahmed and Eng. Mohamed Abdelkader for their continuous involvement, invaluable feedback, and technical direction throughout the year. Their commitment to our learning extended far beyond scheduled meetings, as they provided detailed answers to our many questions ranging from protocol-specific concerns in UCIe, to broader architectural topics in PCIe and other advanced interconnect standards. Their willingness to engage deeply with our work and guide us through complex scenarios had a significant impact on our development.

We are genuinely thankful for the collaborative effort and time invested by everyone who contributed to this experience.

---

## Table of Contents

- List of Figures (Page 4)
- List of Tables (Page 9)
- Terminologies (Page 12)
- Abstract (Page 15)
- **Chapter 1: UCIe Introduction** (Page 16)
  - 1.1. Previous Standards (Page 16)
    - 1.1.1. PCI Express (PCIe) (Page 16)
    - 1.1.2. Compute Express Link (CXL) (Page 16)
    - 1.1.3. Streaming Protocols (e.g., AXI-Stream) (Page 17)
    - 1.1.4. Raw Die-to-Die Interface (RDI) (Page 17)
    - 1.1.5. Advanced Interface Bus (AIB) (Page 17)
  - 1.2. UCIe Motivation (Page 18)
  - 1.3. UCIe Layers Overview (Page 19)
- **Chapter 2: Physical Layer** (Page 24)
  - 2.1. Main Functionalities (Page 24)
    - 2.1.1. Link Initialization and Training (Page 24)
    - 2.1.2. Byte to Lane Mapping (Page 26)
    - 2.1.3. Valid Framing (Page 27)
    - 2.1.4. Clock Gating (Page 27)
    - 2.1.5. Transmitting and Receiving Sideband messages (Page 28)
    - 2.1.6. Scrambling & Training pattern generation (Page 34)
    - 2.1.7. Lane Reversal & Width Degradation & Speed Degradation (Page 35)
  - 2.2. Assumptions and Supported Functionalities (Page 36)
  - 2.3. Architecture (Page 39)
  - 2.4. Methodology (Page 43)
- **Chapter 3: Physical Layer Design** (Page 44)
  - 3.1. Link Training State Machine "LTSM" (Page 44)
  - 3.2. Controller (Page 57)
    - 3.2.1. RDI (Page 57)
    - 3.2.2. Phy_Module (Page 64)
    - 3.2.3. Phy_Module_Partner (Page 69)
    - 3.2.4. Controller Arbiter (Page 72)
  - 3.3. Sideband "SB" (Page 73)
    - 3.3.1. Sideband Transmitter "SB TX" (Page 73)
    - 3.3.2. Sideband Receiver "SB RX" (Page 96)
  - 3.4. Mainband "MB" (Page 111)
    - 3.4.1. Mainband Transmitter "MB TX" (Page 111)
    - 3.4.2. Main band Receiver "MB RX" (Page 141)
- **Chapter 4: UVM Basics** (Page 159)
  - 4.1. Motivation for UVM (Page 159)
  - 4.2. UVM Testbench (Page 160)
    - 4.2.1. Test (Page 160)
    - 4.2.2. Environment (env) (Page 161)
    - 4.2.3. Agent (Page 161)
    - 4.2.4. UVM Configuration Object (Page 162)
    - 4.2.5. Coverage Collector (Page 163)
    - 4.2.6. UVM Class Library (Page 163)
    - 4.2.7. UVM phases (Page 164)
    - 4.2.8. Basic UVM Connections in Testbench Architecture (Page 165)
  - 4.3. Guidelines for Robust Verification of Complex Systems Using UVM (Page 166)
    - 4.3.1. Handling multiclock domain in UVM (Page 166)
    - 4.3.2. Interface Modeling and TB Arch. for Dual-Clock Domain Verification (Page 167)
    - 4.3.3. Managing Process Synchronization in UVM Testbench (Page 167)
- **Chapter 5: Physical Layer Verification** (Page 169)
  - 5.1. Link Training State Machine "LTSM" (Page 169)
    - 5.1.1. Interface Signals (Page 169)
    - 5.1.2. UVM Testbench Architecture (Page 169)
    - 5.1.3. Test Plan (Page 171)
    - 5.1.4. Results (Page 174)
  - 5.2. Controller (Page 177)
    - 5.2.1. RDI (Page 177)
    - 5.2.2. Phy_Module (Page 189)
    - 5.2.3. Phy_Module_Partner (Page 198)
  - 5.3. Sideband "SB" (Page 204)
    - 5.3.1. Sideband Transmitter "SB TX" (Page 204)
    - 5.3.2. Sideband Receiver "SB RX" (Page 220)
  - 5.4. Mainband "MB" (Page 232)
    - 5.4.1. Mainband Transmitter "MB TX" (Page 232)
    - 5.4.2. Mainband Receiver "MB RX" (Page 242)
- **Chapter 6: Sub-Integration Phases** (Page 252)
  - 6.1. Sub-Integration Motive (Page 252)
  - 6.2. Mainband Integration (Page 252)
    - 6.2.1. Integration Steps (Page 252)
    - 6.2.2. Bugs Found and Solved (Page 254)
    - 6.2.3. Simulation results (Page 254)
  - 6.3. Sideband Integration (Page 256)
    - 6.3.1. Integration Steps (Page 256)
    - 6.3.2. Bugs Found and Solved (Page 257)
    - 6.3.3. Simulation results (Page 257)
- **Chapter 7: End-To-End Verification Environment** (Page 259)
  - 7.1. Methodology (Page 259)
    - 7.1.1. Verification Reuse (Page 259)
    - 7.1.2. Encapsulation (Page 259)
  - 7.2. Hierarchical Verification Flow-steps (Page 260)
    - 7.3.1. Active/Passive mode (Page 260)
    - 7.3.2. Solving Namespace Collision Issue (Page 260)
    - 7.3.3. Hierarchal interface versus a top interface with multiple modports (Page 261)
    - 7.3.4. Scoreboard Architecture Design Strategy (Page 261)
  - 7.3. E2E-UVM Architecture (Page 263)
  - 7.4. Sequences & Simulation Scenarios (Page 264)
    - 7.4.1. Reset_flow Sequence (Page 264)
    - 7.4.2. Bringup_flow Sequence (Page 264)
    - 7.4.3. Active_flow Sequence (Page 266)
    - 7.4.4. Simulation Scenarios (Page 266)
  - 7.5. Simulation Results (Page 272)
    - 7.5.1. Bugs Found & Fixed (Page 272)
    - 7.5.2. Coverage Achieved (Page 274)
- **Chapter 8: FPGA Flow** (Page 276)
  - 8.1. FPGA Overview (Page 276)
  - 8.2. FPGA Flow (Page 277)
    - 8.2.1. Linting (Page 277)
    - 8.2.2. Synthesis (Page 280)
    - 8.2.3. Implementation (Page 283)
    - 8.2.4. Simulation (Page 285)
  - 8.3. Challenges and Modifications (Page 286)
- **Chapter 9: Future Work** (Page 288)
  - 9.1. Migration to UCIe x64 Advanced Package (Page 288)
  - 9.2. Lane Repair Mechanism (Page 288)
  - 9.3. MMPL (Multi-Module PHY Logic) Integration (Page 288)
  - 9.4. PHY Interoperability and Multi-Module Configuration Support (Page 288)
  - 9.5. Integration of External Reference IPs as Predictors (Page 289)
- **References** (Page 290)

---

## Terminologies

| Term | Definition |
| :--- | :--- |
| **Ack** | Acknowledge |
| **Addr** | Address |
| **Advanced Package** | This packaging technology is used for performance optimized applications and short reach interconnects. |
| **B2B** | Back-to-Back |
| **BE** | Byte Enable |
| **chiplet** | Integrated circuit die that contains a well-defined subset of functionality that is designed to be combined with other chiplets in a package. |
| **CRC** | Cyclic Redundancy Check |
| **CXL** | Compute eXpress Link |
| **CXL 68B Flit Mode** | This term is used to reference 68B Flit Mode related Protocol features defined in CXL Specification. |
| **CXL 256B Flit Mode** | This term is used to reference 256B Flit Mode related Protocol features defined in CXL Specification. |
| **D2C** | Data-to-Clock |
| **D2D** | Die-to-Die |
| **Domain Reset** | Used to refer to a hardware mechanism that sets or returns all UCIe registers and state machines associated with a given UCIe Link to their initialization values as specified in this document. It is required for both sides of the Link to have an overlapping time window such that they are both in domain reset concurrently. |
| **DP** | Downstream Port |
| **DVSEC** | Designated Vendor-Specific Extended Capability |
| **E2E** | End to end |
| **FDI** | Flit-Aware Die-to-Die Interface |
| **FH** | Flit Header |
| **FIFO** | First In, First Out |
| **Flit** | Link Layer unit of transfer |
| **I/O** | Input/Output |
| **Lane** | A pair of signals mapped to physical bumps, one for Transmission, and one for Reception. A xN UCIe Link is composed of N Lanes. |
| **LCLK** | Refers to the clock at which the Logical Physical Layer, Adapter and RDI/FDI are operating. |
| **LFSR** | Linear Feedback Shift Register |
| **Link/UCIe Link** | A Link or UCIe Link refers to the set of two UCIe components and their interconnecting Lanes which forms a dual-simplex communications path between the two components. |
| **LSM** | Adapter Link State Machine |
| **LTSM** | Link Training State Machine |
| **LSB** | Least Significant Bit |
| **Mainband/MB** | Connection that constitutes the main data path of UCIe. Consists of a forwarded clock, a data valid pin, and N Lanes of data per module. |
| **MMPL** | Multi-module PHY Logic |
| **Module** | UCIe main data path on the physical bumps is organized as a group of Lanes called a Module. For Standard Package, 16 Lanes constitute a single Module. For Advanced Package, 64 Lanes constitute a single Module. |
| **MSB** | Most Significant Bit |
| **MTP** | Management Transport Packet |
| **Nak** | Negatively acknowledge |
| **NOP** | No Operation |
| **Packet** | A block of data transmitted across a network. |
| **PCIe (PCI Express)** | Peripheral Component Interconnect Express. |
| **PCIe Flit Mode** | This term is used to reference Flit Mode related Protocol features |
| **PCIe non-Flit Mode** | This term is used to reference non-Flit Mode related Protocol features |
| **PHY** | Physical Layer |
| **PMO** | Sideband Performant Mode Operation. |
| **RDI** | Raw Die-to-Die Interface |
| **RD_P[N]** | Nth Physical Lane for Data Receiver |
| **remote Link partner** | This term is used throughout this specification to denote the logic associated with the far side of the UCIe Link; to denote actions or messages sent or received by the Link partner of a UCIe die. |
| **Reserved** | The contents, states, or information are not defined at this time. Using any Reserved area (for example, packet header bit-fields, configuration register bits) is not permitted. Reserved register fields must be read only and must return 0 (all 0s for multi-bit fields) when read. For packets transmitted and received over the UCIe Link (mainband or sideband), the Reserved bits must be cleared to 0b by the sender and ignored by the receiver. Reserved encodings for register and packet fields must not be used. Any implementation dependence on a Reserved field value or encoding will result in an implementation that is not UCIe-compliant. The functionality of such an implementation cannot be guaranteed in this or any future revision of this specification. |
| **RVLD_P** | Physical Lane for Valid Receiver |
| **Rx** | Receiver |
| **RXCKSB** | Physical Lane for sideband Clock Receiver |
| **RXDATASB** | Physical Lane for sideband Data Receiver |
| **`{<SBMSG>}`** | Sideband message requests or responses are referred to by their names enclosed in curly brackets. |
| **serial packet** | A 64-bit serial packet is defined on the sideband I/O interface to the remote chiplet |
| **Sideband/SB** | Connection used for parameter exchanges, register accesses for debug/compliance and coordination with remote partner for Link training and management. Consists of a forwarded clock pin and a data pin in each direction. The clock is fixed at 800 MHz regardless of the main data path speed. |
| **Standard Package** | This packaging technology is used for low cost and long reach interconnects using traces on organic package/substrate |
| **TD_P[N]** | Nth Physical Lane for Data Transmitter |
| **TVLD_P** | Physical Lane for Valid Transmitter |
| **Tx** | Transmitter |
| **TXCKSB** | Physical Lane for sideband Clock Transmitter |
| **TXDATASB** | Physical Lane for sideband Data Transmitter |
| **UCIe** | Universal Chiplet Interconnect express |
| **UCIe-3D** | Universal Chiplet Interconnect express for 3D packaging |
| **UCIe-S** | Used to denote x16 Standard Package module. |
| **UCIe chiplet** | A chiplet that complies with the UCIe specification. |
| **UCIe die** | This term is used throughout this specification to denote the logic associated with the UCIe Link on any given chiplet with a UCIe Link connection. It is used as a common noun to denote actions or messages sent or received by an implementation of UCIe. |
| **UCIe Link** | A UCIe connection between two chiplets. These chiplets are Link partners in the context of UCIe since they communicate with each other using a common UCIe Link. |
| **UIE** | Uncorrectable Internal Error |
| **UiRB** | UCIe Register Block |
| **Unit Interval / UI** | Given a data stream of a repeating pattern of alternating 1 and 0 values, the Unit Interval is the value measured by averaging the time interval between voltage transitions, over a time interval sufficiently long to make all intentional frequency modulation of the source clock negligible. |
| **UP** | Upstream Port |
| **Vref** | Reference voltage for receivers |
| **Zero** | Numerical value of 0 in a bit, field, or register, of appropriate width for that bit, field, or register. |
| **RAR** | Register Access Request |

---

## Abstract

The Universal Chiplet Interconnect Express (UCIe) is an open industry standard designed to enable high-bandwidth, low-latency die-to-die communication, allowing seamless integration of chiplets from multiple vendors within a single package. In this project, we designed, implemented, and verified a complete UCIe 2.0 Logical PHY Layer using Verilog and System Verilog, with all components developed entirely from scratch.

The PHY layer serves as a critical bridge, handling reliable data transfer between the UCIe Die-to-Die (D2D) layer and the remote PHY layer on the connected chiplet. The design incorporates all required logical PHY functionalities, including lane-level control, synchronization, and data multiplexing. A key architectural challenge at the top level was the presence of a large number of Clock Domain Crossings (CDCs) across internal module boundaries. Each CDC path was carefully managed through appropriate synchronization logic and verified using CDC-aware verification techniques to ensure data integrity and functional correctness.

Verification was performed using the Universal Verification Methodology (UVM) at both block and top levels. Individual environments were developed for each PHY submodule, and these were vertically reused and integrated into a unified top-level UVM testbench. The design was also synthesized for the Xilinx XCKU15P-FFVE1517-2-E FPGA to support further validation.

---

## Chapter 1: UCIe Introduction

### 1.1. Previous Standards

Before the introduction of Universal Chiplet Interconnect Express (UCIe), several interconnect standards were used to facilitate communication between chiplets and dies within a package or across different packages. Some of the key standards include:

#### 1.1.1. PCI Express (PCIe)
PCIe (Peripheral Component Interconnect Express) is a high-speed, serial point-to-point communication protocol developed by the PCI-SIG consortium. It is the de facto standard for connecting CPUs to peripherals such as GPUs, SSDs, and network cards. PCIe follows a layered architecture:
- **Transaction Layer:** Creates Transaction Layer Packets (TLPs) for memory and I/O transactions.
- **Data Link Layer:** Ensures integrity with ACK/NAK and flow control.
- **Physical Layer:** Handles SERDES-based transmission over PCB traces.

**Limitations in Chiplet Systems:**
- Designed for board-level communication not optimized for ultra-short distances within a package.
- High power consumption due to SERDES overhead.
- Increased latency (~20-100 ns) because of packetization and layered stack.
- Limited bandwidth density compared to parallel, bump-based die-to-die links.

**Integration with UCIe:**
UCIe natively supports PCIe TLPs at its Logical Layer by encapsulating them into fixed-size flits (flow control units). This eliminates the need for traditional PCIe PHYs between dies, reducing power and latency.

#### 1.1.2. Compute Express Link (CXL)
CXL is a high-speed cache-coherent interconnect protocol built on PCIe PHY, standardized by the CXL Consortium. It was developed to enable memory sharing and coherency between CPUs and accelerators.

**Sub-protocols:**
- **CXL.io:** For initialization and configuration (PCIe-like).
- **CXL.cache:** Enables device caching of host memory.
- **CXL.mem:** Allows access to device-attached memory by the host CPU.

**Limitations in Chiplet Systems:**
- Built on PCIe PHY—inherits high latency and power drawbacks.
- Lacks native support for lane redundancy and error resilience.
- Not optimized for on-package, low-latency communication.

**Integration with UCIe:**
UCIe supports all three CXL protocols using unique Protocol IDs:
- PCIe/CXL.io
- CXL.cache
- CXL.mem
This enables CXL-based memory coherency between chiplets within a single package.

#### 1.1.3. Streaming Protocols (e.g., AXI-Stream)
These protocols are widely used in signal-processing and AI accelerators for high-throughput, low-latency communication. Examples include:
- **AMBA AXI-Stream:** Valid/ready handshake model.
- **Custom protocols:** Proprietary formats for specific accelerators or memory controllers.

**Limitations:**
- Often lack reliability (e.g., error correction, retries).
- No address-based transactions.
- Usually point-to-point and not standardized.

**Integration with UCIe:**
UCIe introduces a Streaming Protocol ID (e.g., 0x04) and transport layer support for packetization, CRC, and flow control—bringing standardization and reliability to streaming interconnects.

#### 1.1.4. Raw Die-to-Die Interface (RDI)
RDI is a simplified communication mode that uses the PHY layer directly without full protocol stacks. It is useful for:
- Reusing legacy PHYs like AIB, BoW, or OpenHBI.
- Simple point-to-point communication.

**Features:**
- Minimal latency and power.
- Source-synchronous clocking.
- No flow control or framing layers.

**Support in UCIe:**
RDI is supported with dedicated Protocol Types:
- Raw interface without flow control.
- Raw with minimal flow control.

#### 1.1.5. Advanced Interface Bus (AIB)
AIB is a proprietary parallel die-to-die PHY developed by Intel for EMIB-based multi-chiplet integration. It uses a source-synchronous protocol and supports wide parallel buses.

**Limitations:**
- Proprietary—lacks wide industry adoption.
- Fixed bump pitch ($55\ \mu\text{m}$) limits scalability.
- No integrated error handling (e.g., CRC, retry).
- No standard transport or protocol layers.

**Role in UCIe:**
UCIe can support legacy AIB-based PHYs using Raw Die-to-Die Interface (RDI) mode, enabling reuse of existing infrastructure while benefiting from UCIe's reliability features.

These standards were not specifically designed for the power, latency, and bandwidth requirements of modern chiplet-based architecture, leading to inefficiencies in performance, area, and energy consumption.

---

### 1.2. UCIe Motivation

The semiconductor industry is transitioning from monolithic SoC designs to disaggregated, multi-die architectures (chiplets) due to the limitations of Moore's Law, rising fabrication costs, and the need for functional specialization.

This shift demands a standardized, high-performance die-to-die interconnect optimized for in-package communication. Existing protocols like PCIe and CXL were designed for board-level or rack-scale connectivity and are inefficient for chiplet integration due to their power, latency, and physical layer constraints.

**Gaps in Existing Standards:**
1. **PCIe and CXL Limitations**  
   While PCIe and CXL dominate system-level interconnects, they rely on SERDES-based PHYs designed for long-reach channels ($\ge 25\ \text{mm}$). For chiplet communication ($\le 2\ \text{mm}$ in advanced packaging), these protocols incur unnecessary overhead:
   - High power consumption due to complex equalization and clock recovery.
   - Protocol stacks introduce latency unsuitable for tightly coupled workloads (e.g., cache-coherent CPU-GPU interactions).
   - Lack native support for lane repair, redundancy, or adaptive link tuning critical for yield and reliability in multi-die systems.
2. **Proprietary or Domain-Specific Interfaces**  
   Custom interconnects (e.g., AIB, AXI-Stream) are used in some chiplet designs but suffer from:
   - Vendor lock-in, limiting ecosystem interoperability.
   - No standardized protocol multiplexing or error handling.
   - Inability to seamlessly integrate with higher-level protocols like PCIe or CXL.

**UCIe: A Unified Solution for Chiplet Interconnect**  
The Universal Chiplet Interconnect Express (UCIe) standard addresses these gaps by providing an open, layered, and scalable die-to-die interface optimized for in-package communication. Key innovations from the UCIe specification include:

1. **Protocol Agnosticism and Flexibility**  
   UCIe supports multiple protocol layers over a common physical interface:
   - PCIe Flit Mode and CXL 256B/68B Flit Modes for backward compatibility with existing ecosystems.
   - Streaming Protocol for low-latency, raw data transfers (e.g., AI/ML accelerators).
   - Management Transport Protocol for system manageability and debug.
   - Raw Mode for tunneling proprietary or third-party protocols.
   This enables heterogeneous integration of chiplets (CPUs, GPUs, memory, I/O tiles) while preserving software compatibility with PCIe/CXL stacks.

2. **Optimized Physical Layer for In-Package Use**  
   UCIe defines two PHY classes tailored for different packaging technologies:
   - **Standard Package (2D):** Cost-effective, organic substrate interconnects (10-25 mm reach) for broader compatibility.
   - **Advanced Package (2.5D):** Short-reach ($<2\ \text{mm}$), high-density interconnects (up to 1317 GB/s per die edge at 32 GT/s) with lane repair and redundancy.
   - **UCIe-3D:** Vertical stacking with ultra-low latency ($\le 125\ \text{ps}$) and high bandwidth density ($4000\ \text{GB/s/mm}^2$).
   **Key PHY features:**
   - Forwarded-clock architecture eliminates complex CDR circuits, reducing power and latency.
   - Lane repair and redundancy via spare lanes to improve yield.
   - Low-swing signaling (0.4-0.85 V) for energy efficiency (as low as $0.05\ \text{pJ/bit}$ in UCIe-3D).

3. **Reliability and Efficiency**
   - Flit-based transport with built-in CRC and retry mechanisms ($\text{BER} \le 1\text{e-}27$ for advanced packaging).
   - Multi-protocol multiplexing allows dynamic sharing of link bandwidth between protocols (e.g., CXL.io + CXL.mem).
   - Standardized sideband channel for link initialization, training, and management.

4. **Ecosystem and Scalability**
   - Open standard with defined bump maps, electrical specs, and interoperability rules.
   - Support for retimers to extend UCIe links off-package (e.g., for rack-scale disaggregation).
   - UCIe Debug Architecture (UDA) for pre-bond, post-bond, and system-level testing.

---

### 1.3. UCIe Layers Overview

The Universal Chiplet Interconnect Express (UCIe) architecture is built on a layered model designed to enable reliable, high-performance, and interoperable communication between heterogeneous chiplets integrated into a single package. This layered architecture ensures modularity, scalability, and standardization across chiplet-based systems, making it easier to integrate IP from different vendors and support a wide range of workloads.

UCIe defines three primary layers, each with well-specified roles and responsibilities:
1. Protocol Layer
2. Die-to-Die (D2D) Adapter Layer
3. Physical Layer

Each of these layers works in coordination to transform high-level transactions into high-speed physical data transfers, and back again, while supporting features like flow control, reliability, low latency, and energy efficiency.

> **[IMAGE DESCRIPTION: Figure 1-1: UCIe layers and functionalities]**
> A vertical layered stack diagram showing three main blocks separated by two dashed horizontal interfaces:
> 1. **Top Block:** "Protocol Layer" (white box).
> 2. **Interface 1:** Bidirectional arrow crossing a blue dashed line labeled "Flit-aware D2D Interface (FDI)".
> 3. **Middle Block:** "Die-to-Die Adapter" (peach box). Beside it, a callout box lists:
>    - ARB/MUX (when applicable)
>    - CRC/Retry (when applicable)
>    - Link State Management
>    - Parameter Negotiation
> 4. **Interface 2:** Bidirectional arrow crossing a blue dashed line labeled "Raw D2D Interface (RDI)".
> 5. **Bottom Block:** "Physical Layer" (green box) with a bidirectional arrow at the bottom. Beside it, a callout box lists:
>    - Link Training
>    - Lane Repair (when applicable)
>    - Lane Reversal (when applicable)
>    - Scrambling/De-scrambling
>    - Sideband Initialization and Transfers
>    - Analog Front End
>    - Clock Forwarding

#### 1. Protocol Layer
The Protocol Layer is responsible for handling higher-level protocol-specific operations, such as transaction processing, flow control, and protocol-specific packet formatting. It supports multiple protocols, including:
- PCIe (Peripheral Component Interconnect Express)
- CXL (Compute Express Link)
- Streaming Protocol (for custom/user-defined protocols)
- Management Transport Protocol (for system manageability)

Figure 1-2 shows an example of Header Flit Format for management transport protocol.

> **[IMAGE DESCRIPTION: Figure 1-2: Header Flit Format for Management Transport Protocol]**
> A 256-byte (4 rows $\times$ 64 bytes, indexed +0 to +63 across columns) flit layout diagram:
> - **Byte 0 (+0 to +63):** Flit Chunk 0 64B (from Protocol Layer)
> - **Byte 64 (+0 to +63):** Flit Chunk 1 64B (from Protocol Layer)
> - **Byte 128 (+0 to +63):** Flit Chunk 2 64B (from Protocol Layer)
> - **Byte 192:**
>   - `+0` to `+43`: 44B of Flit Chunk 3 (from Protocol Layer)
>   - `+44`: $\text{FH B0}^b$
>   - `+45`: $\text{FH B1}^b$
>   - `+46` to `+49`: 4B (from Protocol Layer)
>   - `+50` to `+59`: 10B Reserved
>   - `+60`: $\text{C0 B0}^c$
>   - `+61`: $\text{C0 B1}^c$
>   - `+62`: $\text{C1 B0}^c$
>   - `+63`: $\text{C1 B1}^c$

**Key Responsibilities:**
- Generates and processes protocol-specific packets (e.g., TLPs for PCIe, Flits for CXL).
- Manages protocol-level flow control and error handling (if not offloaded to the Adapter).
- Interfaces with the D2D Adapter via the Flit-aware Die-to-Die Interface (FDI).

Figure 1-3 illustrates example configurations of the Protocol Layer and Adapter, including single and multi-protocol setups.

> **[IMAGE DESCRIPTION: Figure 1-3: Configurations of Protocol and Adapter Layers through FDI Interface]**
> Four sub-diagrams (a, b, c, d) showing how Protocol Layers connect across FDI to the Die-to-Die Adapter (which then connects down across RDI):
> - **(a) Single Protocol:** Single "Protocol Layer (PCIe or Streaming)" connected via FDI to "Die-to-Die Adapter".
> - **(b) Single CXL Stack:** Two protocol blocks ("Protocol Layer (CXL.io)" and "Protocol Layer (CXL.cachemem)") feeding into an "Arb/Mux" inside the "Die-to-Die Adapter".
> - **(c) Two CXL stacks multiplexed inside the adapter:** Two pairs of CXL protocol blocks (CXL.io + CXL.cachemem each), each pair feeding an "Arb/Mux", and both Arb/Muxes feeding a "Stack Mux" inside the "Die-to-Die Adapter".
> - **(d) Two Stacks Multiplexed with Enhanced Multi_Protocol_Enable Negotiated:** "Protocol Layer A" and "Protocol Layer B" feeding directly across FDI into a "Stack Mux" inside the "Die-to-Die Adapter".

#### 2. Die-to-Die (D2D) Adapter Layer
The D2D Adapter acts as a bridge between the Protocol Layer and the Physical Layer. It ensures reliable data transfer, handles multiplexing (if multiple protocols are used), and manages link state transitions.

**Key Responsibilities:**
- **Reliable Data Transfer:** Performs CRC computation and retry mechanisms for error recovery.
- **Multiplexing:** Arbitrates between multiple Protocol Layers (if enabled) using stack identifiers.
- **Link State Management:** Coordinates power states (e.g., L1, L2) and link initialization.
- **Parameter Negotiation:** Exchanges capabilities with the remote link partner during initialization.

**Interfaces:**
- **Flit-aware Die-to-Die Interface (FDI):** Connects to the Protocol Layer.
  - Used for transferring protocol Flits (e.g., 68B or 256B Flits) between the Protocol Layer and Adapter.
  - Supports dynamic clock gating and power management handshakes.
- **Raw Die-to-Die Interface (RDI):** Connects to the Physical Layer.
  - Transfers raw data bytes after adding/adjusting Flit headers, CRC, or other metadata.
  - Manages lane repair, clock forwarding, and sideband communication.

Figure 1-4 shows an example for data transfer through RDI interface.

> **[IMAGE DESCRIPTION: Figure 1-4: Data Transfer Timing Diagram through RDI Interface]**
> A timing diagram across clock cycles 0 through 6 showing signals `clk`, `lp_irdy`, `lp_data`, `lp_valid`, and `pl_trdy`:
> - Cycle 0: `lp_irdy` low, `lp_valid` low, `pl_trdy` high, `lp_data` invalid/shaded.
> - Cycle 1: `lp_irdy` and `lp_valid` assert high; `lp_data` presents `Dat0` (sampled because `pl_trdy` is high).
> - Cycle 2: `lp_data` presents `Dat1` (sampled because `pl_trdy` is high).
> - Cycle 3 & 4: `pl_trdy` deasserts low for 2 cycles; `lp_data` holds `Dat2` steady across cycles 3, 4, and 5 until `pl_trdy` re-asserts high in Cycle 5, completing the transfer of `Dat2`.
> - Cycle 6: `lp_irdy` and `lp_valid` deassert low; `lp_data` returns to invalid/shaded state.

Figure 1-5 shows the different configuration between Adapter layer and Physical layer through RDI interface.

> **[IMAGE DESCRIPTION: Figure 1-5: Configurations of Adapter and Physical layers through RDI Interface]**
> Three sub-diagrams (a, b, c) showing RDI connectivity:
> - **(a)** "Die-to-Die Adapter" connected via RDI to "Physical Layer (single module)" atop "AFE".
> - **(b)** "Die-to-Die Adapter" connected via RDI to "Multi-module PHY Logic (two modules)" atop "Module 0 AFE/PHY Logic" and "Module 1 AFE/PHY Logic".
> - **(c)** "Die-to-Die Adapter" connected via RDI to "Multi-module PHY Logic (four modules)" atop "Module 0", "Module 1", "Module 2", and "Module 3 AFE/PHY Logic".

#### 3. Physical Layer
The Physical Layer handles electrical signaling, lane management, and low-level link training. It is divided into sub-components:
- **Logical Physical Layer:** Manages byte-to-lane mapping, clock gating, and sideband communication.
- **Electrical Layer:** Defines the analog front-end (AFE), transmitter/receiver specifications, and channel characteristics.
- **UCIe-3D Layer:** Supports 3D die stacking with vertical interconnect bumps.

Figure 1-6 shows the physical layer components.

> **[IMAGE DESCRIPTION: Figure 1-6: Physical Layer Components]**
> Diagram showing the "Physical Layer" (green block) below the blue dashed "Raw D2D Interface (RDI)" line, subdivided at the bottom into "Sideband/Global" (light blue) and "Electrical/AFE [k slices]" (dark blue). A callout box on the right lists: Link Training, Lane Repair (when applicable), Lane Reversal (when applicable), Scrambling/De-scrambling, Sideband Initialization and Transfers, Analog Front End, and Clock Forwarding.

**Key Responsibilities:**
- **Lane Management:** Performs lane reversal, repair, and redundancy remapping.
- **Link Training:** Initializes the link, calibrates eye width, and negotiates speed/width.
- **Sideband Communication:** Uses a dedicated low-speed link for control messages (e.g., parameter exchanges, register access).

**Interfaces:**
- **Raw Die-to-Die Interface (RDI):** Connects to the D2D Adapter.
  - Transfers raw data bytes with framing signals (e.g., valid, track).
  - Supports clock gating and power management handshakes.
- **Sideband Interface:** Dedicated pins for out-of-band communication (e.g., Link training, management).

---

## Chapter 2: Physical Layer

### 2.1. Main Functionalities

The Logical PHY comprehends the following functions:
- Link initialization, training and power management states
- Byte to Lane mapping for data transmission over Lanes
- Interconnect redundancy remapping (when required)
- Transmitting and receiving sideband messages
- Scrambling and training pattern generation
- Lane reversal
- Width degradation (when applicable)

#### 2.1.1. Link Initialization and Training

The Logical PHY layer in UCIe 2.0 orchestrates a structured sequence to bring up the physical link between chiplets, ensuring signal integrity, alignment, and robustness before data transmission begins. This process comprises multiple basic operations that are repeated across the link establishment which are:

##### 2.1.1.1. Basic Link Training operations

**A. Data to Clock Point Test:**  
This test evaluates the data integrity with clock through the link at a single PI phase. This is done in steps:
1. The Transmitter configures its pattern generation parameters and sends a `{Start Tx Init D to C point test req}` message. The Receiver enables pattern comparison logic and replies with `{Start Tx Init D to C point test resp}` after setup.
2. Transmitter resets its LFSR and sends `{LFSR clear error req}` to clear prior test states. Receiver resets its own LFSR and clears previous error logs, responding with `{LFSR clear error resp}`.
3. Transmitter sends the configured test pattern over the Mainband lanes for the defined number of cycles. Pattern parameters are governed by Tx Pattern Generator Setup and Tx Pattern Mode Setup.
4. Receiver compares incoming data per UI against the expected local pattern. Comparison outcomes are logged internally as part of the Rx compare setup logic.
5. Transmitter sends `{Tx Init D to C results req}` to retrieve error logs. Receiver stops pattern comparison and returns results using `{Tx Init D to C results resp}`.
6. Transmitter halts pattern generation and sends `{End Tx Init D to C point test req}`. Receiver acknowledges with `{End Tx Init D to C point test resp}`, marking test sequence completion.

**B. Data to Clock Sweep Test:**  
Transmitter-driven phase sweep test to evaluate receiver sampling margin across UI. This mode helps characterize system-level timing tolerance by shifting the sampling point (PI phase) and observing data validity across all lanes. The sequence of steps for this test are as follows:
1. The Transmitter configures sweep parameters and sends a `{Start Tx Init D to C eye sweep req}` message. Receiver enables its pattern comparator and responds with `{Start Tx Init D to C eye sweep resp}` once configured.
2. Transmitter resets its LFSR and sends `{LFSR clear error req}` to clear state. Receiver resets its LFSR and clears prior error data, acknowledging with `{LFSR clear error resp}`.
3. Transmitter emits a test pattern defined by Tx Pattern Generator Setup over the Mainband for a configured number of cycles. Pattern ensures deterministic comparison for margin validation.
4. Receiver compares each UI of the incoming data stream to the expected local pattern. Match/mismatch results are logged internally as part of Rx compare setup.
5. Transmitter sends `{Tx Init D to C results req}` to request captured error data. Receiver stops pattern comparison and replies with `{Tx Init D to C results resp}` containing detailed results.
6. Transmitter sweeps through clock PI phases and repeats steps 2-5 at each phase point. This determines the valid sampling window (eye width) through iterative measurement.
7. Transmitter halts pattern output and sends `{End Tx Init D to C eye sweep req}`. Receiver responds with `{End Tx Init D to C eye sweep resp}`, completing the sweep procedure.

Those two basic operations are repeated across different LTSM states through link training where it can be Tx initiated or Rx initiated as well.

##### 2.1.1.2. Link Training State Machine

The UCIe Link establishment process is governed by a defined state machine. Each phase of the bring-up process is encapsulated within a distinct state, enabling precise control, monitoring, and error recovery. The transition between states is driven by sideband detection, Mainband training, clock-data alignment, and protocol negotiation. The figures below provide a high-level overview of each initialization state, detailing its role within the overall training sequence, from initial reset to active link and runtime recovery. These states will be discussed in details in the design chapter later.

**Figure 2-1: State Definitions for Initialization in Specs**

| State | Description |
| :--- | :--- |
| **RESET** | This is the state following primary reset or exit from TRAINERROR. |
| **SBINIT** | Sideband initialization state where the sideband is detected, repaired (when applicable) and out of reset message is transmitted. |
| **MBINIT** | Following sideband initialization, Mainband (MB) is initialized at the lowest speed. Both dies perform on die calibration followed by interconnect repair (when applicable). |
| **MBTRAIN** | Mainband (Data, Clock and Valid signals) speed of operation is set to the highest negotiated data rate. Die-to-Die training of mainband is performed to center the clock with respect to Data. |
| **LINKINIT** | This state is used to exchange Adapter and Link management messages. |
| **ACTIVE** | This is the state in which transactions are sent and received. |
| **$L1/L2$** | Power Management state. |
| **PHYRETRAIN** | This state is used to begin the retrain flow for the Link during runtime. |
| **TRAINERROR** | State is entered when a fatal or non-fatal event occurs at any point during Link Training or operation. |

> **[IMAGE DESCRIPTION: Figure 2-2: Link Training State Machine in Specs]**
> State transition diagram showing:
> - Main vertical progression: `RESET` $\rightarrow$ `SBINIT` $\rightarrow$ `MBINIT` $\rightarrow$ `MBTRAIN` $\rightarrow$ `LINKINIT` $\rightarrow$ `ACTIVE`.
> - `TRAINERROR` can be entered from "Any State Except RESET" and transitions unconditionally back to `RESET`.
> - `L1/L2` transitions to `RESET` ("From L2") or to `MBTRAIN` ("From L1").
> - `PHYRETRAIN` can be entered from `ACTIVE` or `MBTRAIN`, and transitions back to `MBTRAIN`.

#### 2.1.2. Byte to Lane Mapping

The D2D Layer transmits data in bytes, so the PHY maps each byte to a dedicated lane, for example Byte 0 (B0) to Lane 0, B1 to Lane 1, and so on preserving bit order (LSB-first). This fixed mapping ensures consistent byte-to-lane assignment across interface widths (x64/x32/x16), even with degraded modules. The PHY handles lane-to-package adaptations transparently, maintaining data integrity during transmission. Shown in figure (9) [Figure 2-3] an example of bit mapping within a byte transfer showing also the correct valid frame sent within the byte transfer and in figure (10) [Figure 2-4] the byte mapping for the x32 interface.

> **[IMAGE DESCRIPTION: Figure 2-3: Bit Arrangement Within Byte transfer]**
> Waveform diagram spanning 8 UI (4 cycles of `Clock`):
> - `Clock`: 4 full clock cycles (8 edges/UI).
> - `Valid`: High for the first 4 UI (UI 0–3), low for the last 4 UI (UI 4–7).
> - `Data`: Transmits `B0[0]` through `B0[7]` sequentially across the 8 UI (LSB first).

> **[IMAGE DESCRIPTION: Figure 2-4: Byte Mapping for x32 interface]**
> Table mapping UI intervals (rows) across Lanes 0 to 31 (columns):
> - **UI 0 - 7:** `B0` to `B31` across Lanes 0 to 31.
> - **UI 8 - 15:** `B32` to `B63` across Lanes 0 to 31.
> - **UI 16 - 23:** `B64` to `B95` across Lanes 0 to 31.
> - **UI 24 - 31:** `B96` to `B127` across Lanes 0 to 31.
> - **UI 32 - 39:** `B128` to `B159` across Lanes 0 to 31.
> - **UI 40 - 47:** `B160` to `B191` across Lanes 0 to 31.
> - **UI 48 - 55:** `B192` to `B223` across Lanes 0 to 31.
> - **UI 56 - 63:** `B224` to `B255` across Lanes 0 to 31.

#### 2.1.3. Valid Framing

Valid signal is used to frame the transmitted data. For each 8-bit data packet, valid is asserted for the first 4 UI and de-asserted for 4 UI. This will allow data transfer in Raw Format or various Flit Formats using one or multiple valid frames. An example is shown in Figure 11 [Figure 2-5] where Transfer 1 and Transfer 2 can be from the same Flit or different Flits.

> **[IMAGE DESCRIPTION: Figure 2-5: Valid framing example]**
> Waveform showing two back-to-back 8 UI transfers (`Data Byte [N-1:0] Transfer 1` and `Data Byte [N-1:0] Transfer 2`). In each 8 UI window, `Valid` is high for the first 4 UI and low for the remaining 4 UI.

#### 2.1.4. Clock Gating

Forwarded Mainband clocks on the UCIe Link must be gated when Valid signal is low after providing fixed 16 UI (8 cycles) of post-amble clock for half-rate clocking and 32 UI (8 cycles) of post-amble clock for quarter-rate clocking, unless free running clock mode is negotiated or Runtime Recalibration has been requested by the remote Link partner.

Free running clock mode is defined as the mode where the forwarded clock remains toggling even when the Transmitter for Valid is held low and there is no data transfer on the interface. This mode must be supported to allow disabling dynamic clock gating for normal operation or debug. This must be negotiated prior to Mainband Link training through parameter exchange.

> **[IMAGE DESCRIPTION: Figure 2-6: Clock Gating Diagram]**
> Waveform showing three phases:
> 1. **Normal operation:** `Clock` toggles, `Valid` is high during `Data Byte [N-1:0] Transfers`, then `Valid` drops low.
> 2. **Clock Postamble:** Lasts for 16 UI (shown as two 8 UI intervals) while `Valid` is low and `Data` enters `Parked Data Level`, during which `Clock` continues toggling.
> 3. **Clock Gated:** After the 16 UI postamble, `Clock` stops toggling and holds at `Parked Clock Level`.

#### 2.1.5. Transmitting and Receiving Sideband messages

The usage for the sideband Link is to provide an out of band channel for Link training and an interface for sideband access of registers of the Link partner. It is also used for Link Management Packets and parameter exchanges with remote Link partner.

Each module in the PHY Layer supports a sideband interface with a serial data and clock pin pair. The sideband message formats are defined as a 64-bit header with no data, with 32 bits or 64 bits of data.

Sideband transmission is serial following a specific format where a 64-bit serial packet is defined on the I/O interface to the remote die as shown in Figure 13 [Figure 2-7]. 32-bit data is sent using the 64-bit serial packet with MSBs padded with 0b. Two sideband serial packets on the I/O interface are separated by a minimum of 32 bits low as shown in Figure 14 [Figure 2-8]. A sideband message with data would be transferred as a 64-bit header followed by 32 bits of low followed by 64-bit data followed by 32 bits of low and so on.

> **[IMAGE DESCRIPTION: Figure 2-7: Example 64-bit Sideband Serial Packet Transfer]**
> Timing diagram showing `SB Clock` toggling for 64 UI while `SB Message` shifts out bits `D0`, `D1`, ..., `D62`, `D63`, followed by a quiet/low interval of $\ge 32\ \text{UI}$ where both `SB Clock` and `SB Message` remain low.

> **[IMAGE DESCRIPTION: Figure 2-8: Sideband Packet Transmission: Back-to-Back]**
> Timing diagram showing `Sideband Packet 1` (64 UI), followed by a $\ge 32\ \text{UI}$ low gap, followed by `Sideband Packet 2` (64 UI), followed by another $\ge 32\ \text{UI}$ low gap.

The Physical Layer is also responsible for framing and transporting sideband packets over the UCIe Link. Direct sideband access to remote die can originate from the Adapter or the Physical Layer. The Adapter forwards a remote die sideband access over RDI to the Physical Layer for framing and transport. These include register access requests, completions or messages.

##### 2.1.5.1. Sideband Register Access Requests

We have two types of register accessing request: remote die register access request and local register access request.

1. **Remote partner requests:** The Protocol Layer accesses remote die registers indirectly through a sideband mailbox mechanism. These mailbox registers are located within the Adapter, which is responsible for initiating remote register access requests upon receiving a corresponding access trigger via the (FDI). The figure attached below illustrates the mechanism by which the remote die mailbox is accessed, detailing both the role of the Adapter and the responsibilities of the Physical Layer in this process. This mechanism enables indirect register access across dies.

> **[IMAGE DESCRIPTION: Figure 2-9: Mailbox Accessing Mechanism]**
> Vertical sequence flow across four blocks (`Adapter Die 0`, `Physical Layer Die 0`, `Physical Layer Die 1`, `Adapter Die 1`):
> - **1:** Mailbox targeted request over FDI cfg (into Adapter Die 0).
> - **1a:** Mailbox request completed over FDI cfg as soon as mailbox register is updated (out of Adapter Die 0).
> - **2:** Adapter checks credits for remote Adapter; generates remote die request.
> - **3:** Remote die request over RDI cfg (Adapter Die 0 $\rightarrow$ Physical Layer Die 0).
> - **4:** Remote die request over UCIe sideband (Physical Layer Die 0 $\rightarrow$ Physical Layer Die 1).
> - **5:** Request from remote die over RDI cfg (Physical Layer Die 1 $\rightarrow$ Adapter Die 1).
> - **6:** Adapter decoded the request to local Physical Layer and performs the transaction using RDI cfg (bidirectional between Adapter Die 1 and Physical Layer Die 1).
> - **7:** Response for remote die over RDI cfg (Adapter Die 1 $\rightarrow$ Physical Layer Die 1).
> - **8:** Response for remote die over UCIe sideband (Physical Layer Die 1 $\rightarrow$ Physical Layer Die 0).
> - **9:** Response from remote die over RDI cfg (Physical Layer Die 0 $\rightarrow$ Adapter Die 0).
> - **10:** Adapter updates mailbox with relevant information. Status is updated, Read/Write Trigger is cleared by Adapter HW.

2. **Local requests:** The protocol layer has the ability to request access to specific registers via the lower layer, which acts as an intermediary to perform the actual read/write operations on the target hardware.

To facilitate sideband register communication between dies, a well-defined packet format is used for register access operations. This packet encapsulates all necessary control, address, and payload information required to initiate a remote register read or write. The format ensures reliable delivery and interpretation of register-level operations across the UCIe link.

The structure of the register access packet is shown in the figure below. Each field of the packet plays a specific role in framing the transaction, ensuring data integrity, and managing protocol compliance.

**Figure 2-10: Register access packet format.**

| Phase / Field | Bits [31:29] | Bits [28:27] | Bits [26:24] | Bits [23:16] | Bits [15:8] | Bits [7:6] | Bit [5] | Bits [4:0] |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Header: Phase0** | `srcid` | `rsvd` | `tag[4:0]` [28:24] | `be[7:0]` | `rsvd` [15:6] | | `ep` | `opcode[4:0]` |
| **Header: Phase1** | `dp` [31], `cp` [30], `cr` [29] | `rsvd` [28:27] | `dstid` [26:24] | `addr[23:0]` [23:0] | | | | |
| **Data: Phase2** | `data[31:0]` (if applicable, can be 32 bits or 64 bits) | | | | | | | |
| **Data: Phase3** | `data[63:32]` (if applicable, can be 32 bits or 64 bits) | | | | | | | |

*(Note on exact bit boundaries in Phase0/Phase1 from Figure 2-10: Phase0: `[31:29]` srcid, `[28:24]` tag[4:0], `[23:16]` be[7:0], `[15:6]` rsvd, `[5]` ep, `[4:0]` opcode[4:0]. Phase1: `[31]` dp, `[30]` cp, `[29]` cr, `[28:27]` rsvd, `[26:24]` dstid, `[23:0]` addr[23:0].)*

Each field within the register access packet plays a specific and essential role in defining the structure, control, and interpretation of register-level communication across the UCIe interface. The following figure presents a detailed explanation of each field, including its purpose, operational context, and any constraints or reserved values associated with different transaction types.

**Figure 2-11: RAR-packet fields definition.**

| Field | Description |
| :--- | :--- |
| **CP** | Control Parity (CP) is the even parity of all the header bits excluding DP. |
| **DP** | Data Parity is the even parity of all bits in the data payload. If there is no data payload, this bit is set to `0b`. |
| **Cr** | If `1b`, indicates one credit return for credited sideband messages. This field is only used by the Adapter for remote Link partner's credit returns for E2E credits. It is not used for local FDI or RDI credit loops. |
| **Addr[23:0]** | Address of the request. Different opcodes use this field differently. See Table 7-6 for details.<br>The following rules apply for the address field:<br>• For 64-bit request, `Addr[2:0]` is reserved.<br>• For 32-bit request, `Addr[1:0]` is reserved. |
| **BE[7:0]** | Byte Enables for the Request. It is NOT required to be contiguous. `BE[7:4]` are reserved if the opcode is for a 32-bit request. |
| **EP** | Data Poison. If poison forwarding is enabled, the completer can poison the data on internal errors.<br>Setting the EP bit is optional, the conditions for setting it to 1 are implementation-specific. Typical usages involve giving additional FIT protection against data integrity errors on internal data buffers. A Receiver must not modify the contents of the target location for requests with data payload that have the EP bit set. It must return UR for the completion status of requests with an EP bit set. |
| **Tag[4:0]** | Tag is a 5-bit field generated by the requester, and it must be unique for all outstanding requests that require a completion. The original requester uses the Tag to associate returning completions with the original request. |
| **Data** | Payload. Can be 32 bits or 64 bits wide depending on the Opcode. |

The figure below provides a comprehensive listing of all defined opcodes used across the protocol for messages, register access requests and completions. This mapping is critical for proper decoding and handling of sideband messages.

**Figure 2-12: Opcodes of messages.**

| Opcode Encoding | Packet Type |
| :--- | :--- |
| `00000b` | 32b Memory Read |
| `00001b` | 32b Memory Write |
| `00010b` | 32b DMS Register Read |
| `00011b` | 32b DMS Register Write |
| `00100b` | 32b Configuration Read |
| `00101b` | 32b Configuration Write |
| `01000b` | 64b Memory Read |
| `01001b` | 64b Memory Write |
| `01010b` | 64b DMS Register Read |
| `01011b` | 64b DMS Register Write |
| `01100b` | 64b Configuration Read |
| `01101b` | 64b Configuration Write |
| `10000b` | Completion without Data |
| `10001b` | Completion with 32b Data |
| `10010b` | Message without Data |
| `10111b` | Management Port Messages without Data |
| `11000b` | Management Port Message with Data |
| `11001b` | Completion with 64b Data |
| `11011b` | Message with 64b Data |
| Other encodings | Reserved |

The encoding of the source and destination fields is link-dependent, meaning it varies based on the particular link over which the message is conveyed. The following figures outline the encoding schemes used across different link configurations.

**Figure 2-13: RDI sideband: `srcid` and `dstid` encodings on RDI.**

| Field$^a$ | Description |
| :--- | :--- |
| **`srcid[2:0]`** | • `000b`: Stack 0 Protocol Layer<br>• `001b`: D2D Adapter<br>• `011b`: Management Port Gateway (see Section 8.2)<br>• `100b`: Stack 1 Protocol Layer<br>• Other encodings are reserved. |
| **`dstid[2]`** | • `0b`: Local die terminated request<br>• `1b`: Remote die terminated request |
| **`dstid[1:0]`** | **For Local die terminated requests:**<br>• `10b`: Physical Layer<br>• Other encodings are reserved.<br><br>**For Remote die terminated Register Access Requests:**<br>• `dstid[1:0]` is Reserved.<br><br>**For Remote die terminated Register Access Completions:**<br>• `01b`: D2D Adapter<br>• Other encodings are reserved.<br><br>**For Remote die terminated messages:**<br>• `01b`: D2D Adapter message<br>• `10b`: Physical Layer message<br>• `11b`: Management Port Gateway message (see Section 8.2) |

**Figure 2-14: FDI sideband: `srcid` and `dstid` encodings on FDI.**

| Field$^a$ | Description |
| :--- | :--- |
| **`srcid[2:0]`** | • `000b`: Stack 0 Protocol Layer<br>• `100b`: Stack 1 Protocol Layer<br>• Other encodings are reserved. |
| **`dstid[2:0]`** | • `001b`: D2D Adapter<br>• `010b`: Physical Layer<br>• Other encodings are reserved. |

**Figure 2-15: UCIe Link sideband: `srcid` and `dstid` encodings for UCIe Link.**

| Field | Description |
| :--- | :--- |
| **`srcid[2:0]`** | • `001b`: D2D Adapter<br>• `010b`: Physical Layer<br>• `011b`: Management Port Gateway (see Section 8.2)<br>• Other encodings are reserved. |
| **`dstid[2]`** | • `1b`: Remote die terminated request<br>• Other encodings are reserved. |
| **`dstid[1:0]`** | **For Register Access requests:**<br>• `dstid[1:0]` is Reserved.<br><br>**For Remote die terminated Register Access Completions:**<br>• `01b`: D2D Adapter<br>• Other encodings are reserved.<br><br>**For Remote die terminated messages:**<br>• `01b`: D2D Adapter message<br>• `10b`: Physical Layer message<br>• `11b`: Management Port Gateway message (see Section 8.2) |

##### 2.1.5.2. Sideband Completions

After a register access request is successfully received and processed by the remote die, a register completion packet is generated and returned to the requester. This packet confirms the outcome of the operation—whether a read, write, or error response—and includes the relevant data (in the case of a read) along with status information. The completion packet ensures proper synchronization between both ends of the link and plays a critical role in maintaining protocol integrity. Attached below is the completion packet format.

**Figure 2-16: Completion packet field (Register Access Completions).**

| Header / Data | Phase | Bits [31:29] | Bits [28:27] | Bits [26:24] | Bits [23:16] | Bits [15:6] | Bit [5] | Bits [4:0] |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Header** | **Phase0** | `srcid` [31:29] | `rsvd` [28:27] | `tag[4:0]` [28:24] *(Note: spans 28:24 in diagram)* | `be[7:0]` [23:16] | `rsvd` [15:6] | `ep` [5] | `opcode[4:0]` [4:0] |
| **Header** | **Phase1** | `dp` [31], `cp` [30], `cr` [29] | `rsvd` [28:27] | `dstid` [26:24] | `rsvd` [23:3] | | | `Status` [2:0] |
| **Data** *(if completion with data, 32b or 64b)* | **Phase2** | `data[31:0]` | | | | | | |
| **Data** *(if completion with data, 32b or 64b)* | **Phase3** | `data[63:32]` | | | | | | |

Each field in the register completion packet is designed to convey essential information required for the correct interpretation and handling of the response. These fields include control bits to identify the packet type, status indicators to report success or failure, and, in the case of read operations, the actual data returned from the remote register. Additionally, fields such as the byte enable and tag ensure proper mapping to the original request and allow for partial updates or tracking of outstanding transactions. The following figure provides a detailed breakdown of each field, describing its purpose, width, and how it contributes to the overall protocol functionality.

**Figure 2-17: Completion message fields.**

| Field | Description |
| :--- | :--- |
| **Tag[4:0]** | Completion Tag associated with the corresponding Request. The requester uses this to associate the completion with the original request. |
| **CP** | Control Parity. All fields other than "DP" and "CP" in the Header are protected by Control Parity, and the parity scheme is even (including reserved bits). |
| **DP** | Data Parity. All fields in data are protected by data parity, and the parity scheme is even. |
| **Cr** | If `1b`, indicates one credit return for credited sideband messages. This field is only used by the Adapter for remote Link partner's credit returns for E2E credits. It is not used for local FDI or RDI credit loops. |
| **EP** | Data Poison. If poison forwarding is enabled, the completer can poison the data on internal errors.<br>Setting the EP bit is optional, the conditions for setting it to 1 are implementation-specific. Typical usages involve giving additional FIT protection against data integrity errors on internal data buffers. A Receiver must not modify the contents of the target location for requests with data payload that have the EP bit set. It must return UR for the completion status of requests with an EP bit set. |
| **BE[7:0]** | Byte Enables for the Request. Completer returns the same value that the original request had (this avoids the requester from having to save off the BE value). `BE[7:4]` are reserved if the opcode is for a 32-bit request. |
| **Status[2:0]** | **Completion Status:**<br>• `000b` - **Successful Completion (SC):** This can be a completion with or without data, depending on the original request (it must set the appropriate Opcode). If the original request was a write, it is a completion without data. If the original request was a read, it is a completion with data.<br>• `001b` - **Unsupported Request (UR):** On UCIe, this is a completion with 64b Data when a request is aborted by the completer, and the Data carries the original request header that resulted in UR. This enables easier header logging at the requester. Register Access requests that timeout must also return UR status, but for those the completion is without Data.<br>• `100b` - **Completer Abort (CA):** On UCIe, this is a completion with 64b Data, and the Data carries original request header that resulted in UR. This enables easier header logging at the requester.<br>• `111b` - **Stall:** Receiving a completion with Stall encoding must reset the timeout at the requester. Completer must send a Stall once every 4ms if it is not ready to respond to the original request.<br>• Other encodings are reserved.<br>An error is logged in the Sideband Mailbox Status if a CA was received or if the number of timeouts exceed the programmed threshold. For timeouts below the programmed threshold, a UR is returned to the requester. |
| **Data** | Payload. 32 bits or 64 bits depending on the Opcode. |

##### 2.1.5.3. Sideband Messages

Messages sent over the sideband interface can generally be grouped based on whether or not they carry extra data. Some messages—like Link Management (LM) and Vendor Defined Packets (VDPs)—consist only of a header and don't include any additional data. Others, such as Parameter Exchange (PE) messages or certain Vendor Defined messages, do carry a 64-bit data payload alongside the header.

In addition, there are special training handshake messages that help bring up the link and keep both ends in sync. These are handled by the Link Training State Machine (LTSM), and depending on the specific training step, they can be sent either with or without data.

The figures below illustrate the detailed bit-level structure of each message type, including header fields such as source ID, destination ID, opcode, and message codes. This structured packetization enables robust and efficient parsing of control and data information at the receiver.

**Figure 2-18: Message without data packet format.**

| Header / Data | Phase | Bits [31:29] | Bits [28:27] | Bits [26:24] | Bits [23:16] | Bits [15:8] | Bits [7:5] | Bits [4:0] |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Header** | **Phase0** | `srcid` [31:29] | `rsvd` [28:27] | `rsvd` [26:24] | `msgcode[7:0]` [23:16] | `rsvd` [15:5] | | `opcode[4:0]` [4:0] |
| **Header** | **Phase1** | `dp` [31], `cp` [30], `rsvd` [29:27] | | `dstid` [26:24] | `MsgInfo[15:0]` [23:8] | | `MsgSubcode[7:0]` [7:0] | |

**Figure 2-19: Message with data packet format.**

| Header / Data | Phase | Bits [31:29] | Bits [28:27] | Bits [26:24] | Bits [23:16] | Bits [15:8] | Bits [7:5] | Bits [4:0] |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Header** | **Phase0** | `srcid` [31:29] | `rsvd` [28:27] | `rsvd` [26:24] | `msgcode[7:0]` [23:16] | `rsvd` [15:5] | | `opcode[4:0]` [4:0] |
| **Header** | **Phase1** | `dp` [31], `cp` [30], `rsvd` [29:27] | | `dstid` [26:24] | `MsgInfo[15:0]` [23:8] | | `MsgSubcode[7:0]` [7:0] | |
| **Data** | **Phase2** | `data[31:0]` | | | | | | |
| **Data** | **Phase3** | `data[63:32]` | | | | | | |

##### 2.1.5.4. Flow Control & Operation on RDI

For each Transmitter associated with RDI, a design time parameter of the interface is used to determine the number of credits advertised by the Receiver, with a maximum of 32 credits. Each credit corresponds to 64 bits of header and 64 bits of potentially associated data. Thus, there is only one type of credit for all sideband packets, regardless of how much data they carry.

Every Transmitter/Receiver pair has an independent credit loop. For example, on RDI, credits are advertised from Physical Layer to Adapter for sideband packets transmitted from the Adapter to the Physical Layer; and credits are also advertised from Adapter to the Physical Layer for sideband packets transmitted from the Physical Layer to the Adapter. The Transmitter must check for available credits before sending Register Access requests and Messages.

The Transmitter must not check for credits before sending Register Access Completions, and the Receiver must guarantee unconditional sinking for any Register Access Completion packets.

Messages carrying requests or responses consume a credit on RDI, but they must be guaranteed to make forward progress by the Receiver and not get blocked behind Register Access requests. RDI gives a dedicated signal for sideband credit returns across those interfaces.

All Receivers associated with RDI must check received messages for data or control parity errors, and these errors must be mapped to Uncorrectable Internal Errors (UIE) and transition RDI to LinkError state.

#### 2.1.6. Scrambling & Training pattern generation

Output data lanes are scrambled before being sent on UCIe using a Linear Feedback Shift Register (LFSR). The LFSR uses the same polynomial as PCIe:
$$G(X) = X^{23} + X^{21} + X^{16} + X^{8} + X^{5} + X^{2} + 1$$
The seed of the LFSR is Lane dependent, and based on the Logical Lane number and the seed value for Lane number is modulo 8 as shown in Figure 2-20.

**Figure 2-20: LFSR Seed Values.**

| Lane | Seed |
| :--- | :--- |
| 0 | `23'h1DBFBC` |
| 1 | `23'h0607BB` |
| 2 | `23'h1EC760` |
| 3 | `23'h18C0DB` |
| 4 | `23'h010F12` |
| 5 | `23'h19CFC9` |
| 6 | `23'h0277CE` |
| 7 | `23'h1BB807` |

> **[IMAGE DESCRIPTION: Figure 2-21: LFSR Implementation.]**
> Block schematic of a 23-stage shift register (`D0` through `D22`) with initial seed loading muxes on each stage (`Seed D0` through `Seed D22`):
> * The feedback output from `D22` is XORed with `Data_In` to produce `Data_Out`.
> * The feedback line from `D22` also taps into XOR gates placed before stages `D2`, `D5`, `D8`, `D16`, and `D21`, implementing the polynomial $X^{23} + X^{21} + X^{16} + X^{8} + X^{5} + X^{2} + 1$.

Through Link Initialization and Training there are 4 patterns sent:
1. **SBINIT pattern:** This is a 64 UI of clock pattern (`1010...`) and 32 UI low sent on Serial Sideband data Lane with clock at SBINIT state to detect clock and data and perform accurate synchronization.
2. **Valid pattern:** 128 iterations of (`1111 0000`) with the least significant bit first.
3. **Per-Lane ID pattern:** 128 iterations of Per-Lane ID which is a 16-bit ID unique for each lane used to detect lane reversal in Mainband data lanes. Its format is as shown below.

**Figure 2-22: Lane ID Standard Package Module**

| Logical Lane Number | Lane ID | Logical Lane Number | Lane ID |
| :--- | :--- | :--- | :--- |
| 0 | `00000000b` | 8 | `00001000b` |
| 1 | `00000001b` | 9 | `00001001b` |
| 2 | `00000010b` | 10 | `00001010b` |
| 3 | `00000011b` | 11 | `00001011b` |
| 4 | `00000100b` | 12 | `00001100b` |
| 5 | `00000101b` | 13 | `00001101b` |
| 6 | `00000110b` | 14 | `00001110b` |
| 7 | `00000111b` | 15 | `00001111b` |

**Figure 2-23: Per-Lane ID Format**

| Bit | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Pattern** | `0` | `1` | `0` | `1` | $\text{Lane ID}^a$ `[7:0]` | | | | | | | | `0` | `1` | `0` | `1` |

The Figure below shows lane ID examples and how it differs from one lane to another.

**Figure 2-24: Per_Lane ID Example**

| Bit | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Lane 1** | `0` | `1` | `0` | `1` | `1` | `0` | `0` | `0` | `0` | `0` | `0` | `0` | `0` | `1` | `0` | `1` |
| **Lane 31** | `0` | `1` | `0` | `1` | `1` | `1` | `1` | `1` | `1` | `0` | `0` | `0` | `0` | `1` | `0` | `1` |

4. **LFSR pattern:** 4K iterations of inserting zero input to the scrambler and sending the output.

#### 2.1.7. Lane Reversal & Width Degradation & Speed Degradation

PHY Layer must support Lane reversal of Mainband data lanes within a module. After detecting physical lane reversal in Link Initialization phase—for example, if physical Data Lane 0 on local die is connected to physical Data Lane $(N-1)$ on the remote die (physical Data Lane 1 is connected to physical Data Lane $N-2$ and so on)—the Die0 Tx should be able to reverse its lane mapping to account for this physical lane reversal.

In the case of x16 Standard Package modules where Lane repair is not supported, resilience against faulty Lanes is provided by configuring the Link to a x8 width (Logical Lanes 0 to 7 or Logical Lanes 8 to 15, which exclude the faulty Lanes). For example, if one or more faulty Lanes are in logical Lane 0 to 7, the Link is configured to x8 width using logical Lanes 8 to 15. The configuration is done during Link initialization or retraining. Transmitters of the disabled Lanes are tri-stated and Receivers are disabled. And if width degradation is not an option (the faulty lanes are distributed not in a significant half), speed degradation is applied where both Dies scale down their speed trying to use the faulty data lanes.

---

### 2.2. Assumptions and Supported Functionalities

#### Assumptions Considered During the Implementation of Our UCIe Protocol Variant

* **Memory-Mapped Control Access:**
  It is assumed that a memory controller is present, facilitating access to the UIRB via memory-mapped registers. These registers, such as `sw_exit`, are accessible through standard read/write operations during both simulation and software-based interaction.
* **Message Completion – `MBRX_Done`:**
  When the D2D layer initiates a PHY Retrain, the transmitter ensures any in-flight message is completely flushed by transmitting valid data over four consecutive cycles. This duration accounts for a worst-case message size of 256 bytes. Internally, the transmitter typically pipelines 64-byte chunks, requiring approximately three cycles to prepare each. If no new valid data is observed within three cycles after the final bit of the last chunk, the system concludes that transmission is complete, and the receiver is idle.
* **Inter-Message Timing:**
  The time gap between consecutive message receptions is approximately 96 `sbclk` cycles and 120 `lclk` cycles, reflecting typical link utilization patterns and protocol processing delays.
* **Configuration Interface Clocking:**
  All configuration space transactions are synchronized to the `LCLK` domain to maintain consistency and avoid metastability.
* **UIRB Response Time:**
  The UIRB (Unified Interface Register Block) is designed to respond with the requested register data within a maximum of five `Lclk` cycles.
* **Read RAR Response Format:**
  For read operations targeting remote accessible registers, the response includes the full 64-bit value of the requested register. Additionally, the byte enable (`BE`) field is attached within the completion packet and is subsequently interpreted by the D2D interface logic.
* **Fatal UIE Handling:**
  Upon detection of a fatal Uncorrectable Internal Error (`UIE`), the D2D layer ceases data transmission across the interface, allowing the system to gracefully transition to a safe state.
* **Link Training Constraint:**
  The link training process, triggered by `start_UCIE_link`, is assumed to only initiate when the system is in the `RESET` state, ensuring state consistency and avoiding undefined transitions.
* **Training Timeout Handling:**
  If a timeout occurs during link training—specifically due to the repeated triggering of the `sbinit_pattern`—the `pl_error` signal is asserted to the adapter, indicating a protocol-level fault.
* **State Transition Protocol:**
  The adapter is allowed to issue only one state request per transition of the `pl_state_sts` signal, ensuring serialized and traceable state changes.
* **Synchronized Die Behavior:**
  Illegal protocol transitions are not expected from the remote die. Both dies adhere to a synchronized handshake mechanism, ensuring they move through protocol states together and maintain proper link alignment.
* **Internal Storage of Critical Fields:**
  Some parameters required for message generation such as the error threshold are assumed to be stored internally within the module itself. This reduces memory access overhead and enhances performance.

#### Selected Features Implemented in Our UCIe Protocol Variant

Our UCIe protocol variant does not implement all the features outlined in the official specification. Below is a list of the selected features that have been implemented:

* **Retimer Support:**
  Our UCIe protocol variant does not support retimers and therefore does not extend connectivity beyond the package using off-package interconnect technologies such as electrical or optical cables.
* **Packaging Support:**
  Our UCIe protocol variant supports the Standard Package option only. It does not support the Advanced Package option, as the design targets longer-reach, cost-effective interconnects rather than performance-optimized short-reach implementations, and accordingly, Interconnect Redundancy Remapping is not supported.
* **Module Configuration Support:**
  The single-module configuration with x16 lanes is supported, while multi-module configurations are not supported. The key difference lies in the operational independence of single-module configurations, where each module uses a dedicated Adapter and may function at varying data rates and widths. In contrast, multi-module configurations require tight synchronization, with all modules sharing a common Adapter and operating at the same data rate and width.
* **Flit Format Handling in Error Scenarios:**
  Different protocols, such as PCIe and CXL, define varying flit formats—68B and 256B, respectively. While these formats differ in size and structure, the Main-Band is designed to handle the largest supported flit format to ensure reliable operation during error-triggered state transitions. This capability ensures protocol flexibility and robust error handling across diverse interface configurations.
* **Bit Reception Granularity:**
  Single Data Rate (SDR) operation is supported, while Double Data Rate (DDR) is not supported. The difference lies in the data transfer rate per clock cycle—SDR transmits and receives one bit per cycle, ensuring deterministic timing and straightforward alignment, whereas DDR would require handling two bits per cycle, increasing complexity.
* **Main-Band Clock Gating Behavior:**
  Free running clock mode is supported, while mandatory clock gating after the `Valid` signal de-asserts is not enforced in this mode. The key difference lies in the clock behavior during inactive periods: in standard operation, forwarded Main-Band clocks must be gated after providing a fixed postamble (16 UI for half-rate or 32 UI for quarter-rate), whereas in free running mode, the clocks continue toggling regardless of the `Valid` signal state.
* **Sideband PMO Capability:**
  Sideband PMO is not supported, while standard sideband operation without PMO is supported. The difference lies in the timing between data transfers—when PMO is enabled, the 32-UI dead time between consecutive 64-UI sideband data transfers is eliminated, allowing back-to-back transmission. Without PMO, this dead time remains required, ensuring defined gaps between transfers.
* **Tx Pattern Mode Support:**
  Continuous mode is supported, while burst mode is not supported. The difference lies in the pattern transmission behavior during training tests: continuous mode maintains a steady stream of test patterns, aligning with all currently defined training procedures.
* **LTSM State Support:**
  All Link Training State Machine (LTSM) states are supported except for the Power Management state, which is not implemented as there is no power management mechanism implemented.
* **Messages supported over SB Link:**
  RARs, Completions, and D2D Requests are supported over the Sideband (SB) Link, while the Management Transport Protocol (MTP) and DMS messages are not supported. The difference lies in their purpose—RARs, Completions, and D2D Requests handle essential communication for runtime operations, whereas MTP and DMS messages are primarily used for diagnostics and support of the UCIe Debug & Test Architecture, which is not implemented in the current system.
* **Width Degradation:**
  Only Width Degradation from 16 to 8 Lanes is supported, as Interoperability is not supported in this variant (where it allows for further degradation from 8 to 4).
* **No Speed Degradation Support:**
  The design does not support dynamic link speed degradation. As a result, it lacks resilience in adapting to deteriorating link quality and operates solely in single data rate (SDR) mode for mainband transmission.
* **Data Rate Support:**
  All data rates from 4 to 32 Gbps are supported. This is achieved by adjusting the MBRX FIFO depth to accommodate the maximum clock ratio between the system clock and the selected data rate, ensuring reliable data handling across the full range of supported speeds.
* **RDI Interface Configuration:**
  The RDI Interface for D2D messages is configured to use the maximum supported width of 32 bits (other available options are 8 and 16 bits), while the RDI Interface for Main-Band data is set to the minimum supported width of 64 bytes (other available options are 128 and 256 bytes).

---

### 2.3. Architecture

> **[IMAGE DESCRIPTION: Figure 2-25: PHY Layer Architecture Level 1.]**
> High-level block diagram of `Physical Layer "PHY"` showing four top-level blocks and their bidirectional/unidirectional connections:
> * `LTSM` $\leftrightarrow$ `Controller`
> * `LTSM` $\leftrightarrow$ `MB`
> * `LTSM` $\rightarrow$ `SB`
> * `Controller` $\leftrightarrow$ `MB`
> * `Controller` $\leftrightarrow$ `SB`

> **[IMAGE DESCRIPTION: Figure 2-26: PHY Layer Architecture Level 2.]**
> Expanded block diagram of `Physical Layer "PHY"` detailing internal blocks within each top-level module:
> * **`LTSM`:** Interfaces with `Controller` ($\leftrightarrow$), `Main-Band` ($\leftrightarrow$), and `SB_TX` ($\rightarrow$).
> * **`Controller`:** Contains `Module`, `RDI`, and `Module Partner`, all feeding into `Arbiter`.
> * **`Main-Band`:** Contains `MB_TX` and `MB_RX`.
> * **`Side Band`:** Contains `SB_TX` and `SB_RX`.

> **[IMAGE DESCRIPTION: Figure 2-27: PHY Layer Architecture Level 3.]**
> Detailed architectural diagram of `Physical Layer "PHY"` showing all internal sub-blocks and state machines:
> * **`LTSM`:** Main FSM (`RESET_State`, `SBINIT_State`, `MBINIT_State`, `MBTRAIN_State`, `LINKINIT_State`, `ACTIVE_State`, `TRAINERROR_State`, `PHYRETRAIN_State`) coupled with `MBINIT_FSM` and `MBTRAIN_FSM`.
> * **`Controller`:** `RDI`, `Module`, `Module Partner`, and `Controller Arbiter`.
> * **`MB`:**
>   * `MB_TX`: `Async_FIFO_1`, `Async_FIFO_2`, `TX Controller`, `Valid Pattern Generator`, `Valid Serializer`, `Byte to Lane Mapper`, `Per-Lane ID Generator`, `Lane Serializer`, and `LFSR PerLane`.
>   * `MB_RX`: `Valid Checker`, `Enable Generator`, `De-serializer`, `LFSR`, `Per-Lane IDs`, `Data Comparator`, and `De-Mapper` (`Async_FIFO` + `Write Control`).
> * **`SB`:**
>   * `SB_RX`: `Deserializer`, `Pattern Detector`, `Async_Fifo`, `Decoder`, `Completion packet_buffer`, `Sync_fifo`, `Request packet_buffer`, `Priority Register`, and `Up_Down Counter`.
>   * `SB_TX`: `WR_Control & Parity Check`, `Sync FIFO`, `Decoder`, `Priority Encoder`, `Credits Handler`, `Asyn FIFO`, `TX FSM`, `Pattern Generator`, `Clock Generator`, `Serializer`, and `Timers`.

The PHY layer is responsible for a wide range of functionalities, which our architecture organizes into two primary categories: **Controlling** and **Data Forwarding**. Each of these categories is further subdivided into specific subcategories.

1. **Controlling**
   This category includes the following subcomponents:
   * **State Transition Management:** Handled by the `LTSM` module, which oversees the transition between operational states.
   * **Training States Handshakes and Test Management:** Managed by the `Phy_Module` and `Module_Partner`, which are submodules within the Controller Module, in addition to the MB Bring Up Phase Modules.
   * **RDI Interface Interaction:** This functionality is supported by the SBTX LCLK Domain Blocks, SBRX LCLK Domain Blocks, and the `RDI_Module`, another submodule within the Controller Module.

2. **Data Forwarding**
   This category is divided into:
   * **Main Data Handling:** Executed by the MB Post Bring Up Phase Module.
   * **Control Message Handling:** Managed by the SB Module.

> **[IMAGE DESCRIPTION: Figure 2-28: PHY Layer Functionalities Categories]**
> Hierarchical tree diagram classifying `PHY Layer Functionalities` into:
> * **Controlling:**
>   * *Training States Handshakes & Test Management:* `Phy_Module`, `Module_Partner`, `MB Bring Up Phase Modules`
>   * *States Transition:* `LTSM`
>   * *RDI Interface Interaction:* `RDI_Module`, `SBTX LCLK Domain Modules`, `SBRX LCLK Domain Modules`
> * **Data Forwarding:**
>   * *Main Data Handling:* `MB Post Bring Up Phase Modules`
>   * *Control Messages Handling:* `SB`

#### SBTX & MBRX Architecture
The architecture of both MBRX and SBTX are primarily based on a modular design approach, wherein the functionality assigned to each module is further decomposed into more specific categories depending on the system's operational state.

* **MBRX Architecture:**
  In the case of MBRX, the architecture is divided into two main sets of sub-blocks:
  * **Bring-Up Phase Blocks:** These are responsible for executing tests on the data lanes of the MB module. Since MB lanes are categorized into Valid and Data lanes, each lane has a dedicated sub-block tailored to handle its specific functionality.
  * **Post Bring-Up Phase Blocks:** This phase is entered once all training states have been completed. These blocks take over the main data handling responsibilities, while the bring-up phase blocks transition to an idle state.
  Additionally, the MBRX architecture adopts a Control and Data Path separation model, where all functional blocks are governed by centralized controllers responsible for their configuration and activation.

* **SBTX Architecture:**
  The SBTX module interacts with various components such as the SB lanes, D2D interface, UIRB, and SBRX. For each of these external entities, a dedicated sub-block exists within the SBTX architecture to manage communication and coordination.
  A key architectural feature of SBTX is its implementation of a **Distributed Triggering Mechanism**, wherein functional blocks support each other not by executing each other's tasks, but by generating trigger signals. These signals are then received and processed by the respective dedicated blocks, ensuring coordinated yet decoupled operation across the system.

#### MB_TX Architecture
This part of the PHY layer is mainly responsible for handling the transmission of different data and valid tests and is also considered as the main transmitter of D2D data in `ACTIVE` state, so its architecture was divided into sub-blocks or sub-modules—each dedicated for transmitting a specific test and one other block responsible for active data transmission—while keeping all these modules controlled by control signals driven from a central `MB_TX Controller` to ensure correct tests and data handling without corruption or any data losses, where the `MB_TX Controller` makes its decisions based on the current LTSM state and status signals from the sub-modules blocks.

#### LTSM Architecture
The Link Training State Machine (LTSM) is the core sequencing and orchestration unit within the PHY layer of the UCIe protocol. It governs the link's lifecycle, ensuring proper progression through its initialization, training, activation, and retraining phases. Architecturally, LTSM is composed of a main control state machine, two nested sub-state machines for initialization and training, and a set of coordinating interfaces with various subsystems such as the RDI, Main-Band (MB), and Side-Band (SB) layers.

At the heart of the LTSM lies a primary finite state machine that defines the operational phases of the PHY link. Each transition between these states is controlled by Side-Band handshakes, error indicators, timeout counters, and retraining requests.
* The `MBINIT` sub-state machine operates only within the `MBINIT` main state and is responsible for executing the initial PHY configuration process.
* The `MBTRAIN` FSM is a second-level state machine active only during the `MBTRAIN` phase. It governs the complete lane and timing calibration process including voltage reference validation, center alignment, and deskewing.

To ensure robustness, the LTSM incorporates a timeout supervision mechanism via a programmable counter. This counter resets on any sub-state change and is used to detect stall conditions within each state. If a state persists beyond a defined threshold (typically 8ms), the system forcibly transitions to `TRAINERROR` to recover the link.

The LTSM module is the central authority for PHY layer coordination in a UCIe link. With its hierarchical FSM design, robust timeout logic, and precise interface coordination, it ensures high-speed link initialization, adaptive training, retraining, and error recovery. Its modular sub-FSMs for `MBINIT` and `MBTRAIN` stages allow it to finely control each phase of the PHY setup, making it a critical part of a reliable chiplet-to-chiplet communication interface.

#### Controller Architecture
The Controller block resides in the local die and plays a pivotal role in PHY coordination. It operates as a central controller interfacing with various PHY components such as the `MB_RX`, `MB_TX`, `SB_RX`, `SBTX` and the Link Training State Machine (`LTSM`). Its responsibilities span across test handling, state transitions, error handling, parameter resolution, and side-band message handling.

It ensures seamless collaboration between `MB_TX`, `MB_RX`, `SBTX`, `LTSM` and the `SB_RX` by distributing control through dedicated signals. It is considered as the main brain of the PHY layer that decides the occurrence of all state transitions. This modular and signal-driven design ensures flexibility, scalability, and protocol compliance in high-speed interconnects such as UCIe.

---

### 2.4. Methodology

To manage the complexity and evolving nature of the design and verification process, this project adopted an **Agile development methodology** as the underlying framework. Agile practices were applied consistently across both the FPGA prototyping flow and the UVM-based verification environment, enabling iterative development, early validation, and continuous improvement.

The FPGA implementation process benefited from Agile's iterative structure, which allowed the design to be refined through cycles of simulation, synthesis, and hardware bring-up. This approach reduced integration risks and enabled early detection of hardware-specific bugs.

Within the UVM environment, Agile methodology allowed the team to incrementally build reusable verification components such as:
* Agents, monitors, and drivers for individual interfaces.
* Scoreboards and coverage models for tracking correctness and completeness.
* Sequences for protocol training, normal operation, and error injection.

Each sprint delivered new test scenarios or improved coverage, enabling a coverage-driven verification strategy that evolved with the design. Feedback loops between simulation results, waveform inspection, and assertion violations were tightly integrated into the Agile cycles.

---

## Chapter 3: Physical Layer Design

### 3.1. Link Training State Machine "LTSM"

The LTSM is a critical state machine in the UCIe protocol that manages the initialization, training, and operational status of the physical link between chiplets. It ensures reliable communication by handling:
* Link initialization
* Clock synchronization
* Signal integrity calibration
* Error recovery
* Power State Transitions

These functionalities have been achieved using the following LTSM module architecture as shown in Figure 3-1:

> **[IMAGE DESCRIPTION: Figure 3-1: LTSM States Diagrams]**
> Three-part state transition diagram:
> 1. **Center (`LTSM States`):**
>    * `RESET_State` $\rightarrow$ `SBINIT_State` $\rightarrow$ `MBINIT_State` $\rightarrow$ `MBTRAIN_State` $\rightarrow$ `LINKINIT_State` $\rightarrow$ `ACTIVE_State`.
>    * `MBINIT_State` has bidirectional links with `MBINIT_FSM`.
>    * `MBTRAIN_State` has bidirectional links with `MBTRAIN_FSM`.
>    * `TRAINERROR_State` receives transitions from `SBINIT_State`, `MBINIT_State`, `MBTRAIN_State`, `LINKINIT_State`, and `ACTIVE_State`, and transitions to `RESET_State`.
>    * `PHYRETRAIN_State` receives transitions from `MBTRAIN_FSM` and `ACTIVE_State`, and transitions back to `MBTRAIN_FSM`.
> 2. **Right (`MBINIT FSM`):**
>    * Sequential chain: `PARAM` $\rightarrow$ `CAL` $\rightarrow$ `REPAIRCLK` $\rightarrow$ `REPAIRVAL` $\rightarrow$ `REVERSALMB` $\rightarrow$ `REPAIRMB`.
> 3. **Left (`MBTRAIN FSM`):**
>    * Sequential chain: `VALVREF` $\rightarrow$ `DATAVREF` $\rightarrow$ `SPEEDIDLE` $\rightarrow$ `TXSELFCAL` $\rightarrow$ `RXCLKCAL` $\rightarrow$ `VALTRAINCENTER` $\rightarrow$ `VALTRAINVREF` $\rightarrow$ `DATATRAINCENTER1` $\rightarrow$ `DATATRAINVREF` $\rightarrow$ `RXDESKEW` $\rightarrow$ `DATATRAINCENTER2` $\rightarrow$ `LINKSPEED` (exits downward to `LINKINIT_State`).
>    * From `LINKSPEED`, a branch loops back via `REPAIR` $\rightarrow$ `TXSELFCAL`, or directly back to `SPEEDIDLE`.

LTSM has an interface with Controller, Configurable Space "UIRB", RDI Interface, Sideband Receiver, Mainband Transmitter, and Mainband Receiver as shown in Figure 3-2:

> **[IMAGE DESCRIPTION: Figure 3-2: LTSM Interface]**
> Block diagram of `LTSM` with clock `lclk` and reset `sys_rst` at the top:
> * **Left (`Controller`):**
>   * Inputs to LTSM: `sb_p_done`, `sb_exit`, `trainerror_hs`, `repair_req`, `speedidle_req`, `retrain_hs`, `retrain_encoding[2:0]`.
>   * Outputs from LTSM: `cs[2:0]`, `mbinit_cs[2:0]`, `mbtrain_cs[3:0]`, `ltsm_timeout`.
> * **Right:**
>   * From `RDI Interface`: `lp_state_req[3:0]`, `lp_stall_ack` (inputs).
>   * From `Configuration Space "UIRB"`: `sw_exit` (input).
>   * To `SB_RX`: `active_flag` (output).
>   * To `MB_RX` & `MB_TX`: `mb_op[4:0]` (output), `pl_trdy` (output to `MB_TX`), `full` (input from `MB_TX`).

All signals of the LTSM top module are fully described in Tables 3-1 and 3-2:

**Table 3-1: LTSM Signals Description (sheet 1 of 2)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `lclk` | Input | 1 | **From Interface:** Link clock signal. |
| `sys_rst` | Input | 1 | **From Interface:** Active-low asynchronous link reset signal. |
| `lp_state_req` | Input | 4 | **From RDI Interface:** Adapter request to Physical Layer to request state change. |
| `lp_stall_ack` | Input | 1 | **From RDI Interface:** Signal is an indication from the Adapter Layer to the Physical Layer that all Flits are properly aligned and transmission is stalled. |
| `sw_exit` | Input | 1 | **From Configuration Space:** Signal indicates that software has written a 1 to the Start UCIe Link Training bit in the UCIe Link Control register (within the DVSEC), triggering the initiation or restart of the link training process. |
| `full` | Input | 1 | **From MB TX:** Signal indicates if its active state FIFO is full or not for continuing or stopping accepting data from the RDI interface. |
| `sb_p_done` | Input | 1 | **From Controller:** Signal indicating that all in-progress sideband packets have finished transmission before entering the RESET state. |
| `sb_exit` | Input | 1 | **From Controller:** Signal indicating that all necessary sideband state transitions have completed, allowing the state machine to proceed to the next state. |
| `trainerror_hs` | Input | 1 | **From Controller:** Signal indicating that the handshake for entering the TRAINERROR state has completed. |
| `repair_req` | Input | 1 | **From Controller:** Signal that requests the LTSM to enter REPAIR state. |
| `speedidle_req` | Input | 1 | **From Controller:** Signal that requests the LTSM to enter SPEEDIDLE state. |
| `retrain_hs` | Input | 1 | **From Controller:** Signal indicating that the handshake for entering the RETRAIN state has completed. |
| `retrain_encoding` | Input | 3 | **From Controller:** Encoding that indicates the target state to transition to from the RETRAIN state. |
| `cs` | Output | 3 | **To Controller:** A state variable representing the current state of the main LTSM. |
| `mbinit_cs` | Output | 3 | **To Controller:** A state variable representing the current sub-state of the MBINIT FSM. |

**Table 3-2: LTSM Signals Description (sheet 2 of 2)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `mbtrain_cs` | Output | 4 | **To Controller:** A state variable representing the current sub-state of the MBTRAIN FSM. |
| `ltsm_timeout` | Output | 1 | **To Controller:** Signal indicates that a timeout condition has occurred during the LTSM process when 8 milliseconds have elapsed without completing the required state transition. |
| `active_flag` | Output | 1 | **To SB RX:** Signal that indicates the LTSM is currently in the ACTIVE state. |
| `mb_op` | Output | 5 | **To MB TX and MB RX:** Encoding that translates transitions from the LTSM encoding to the MB encoding. |
| `pl_trdy` | Output | 1 | **To MB TX:** Signal indicates that PHY is ready to accept data from Adapter and data can be written in the `MB_TX` FIFO. |

#### LTSM States Description

**Table 3-3: LTSM States Description (sheet 1 of 4)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **RESET** | The RESET state is the initial state of the UCIe LTSM, ensuring a clean and controlled start before link initialization.<br>In this state:<br>• All new or pending sideband register access requests are treated as Unsupported Requests, with completions and credits returned to the Adapter.<br>• Any pending completions are discarded.<br>• Vendor Defined Messages are dropped or logged as errors.<br>• No data transmission occurs, ensuring the link starts from a known, stable condition. | **Transition to SBINIT** when either of the following conditions is met after remaining in RESET for at least 4 ms:<br>• **Software-triggered:** A write of 1 to the Start UCIe Link Training bit in the UCIe Link Control register (within the DVSEC).<br>• **Pattern detection:** Detection of the SBINIT pattern on any sideband RX clock/data pair, defined as two consecutive iterations of 64-UI clock pattern followed by 32-UI low period. |

**Table 3-4: LTSM States Description (sheet 2 of 4)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **SBINIT** | The SBINIT state is responsible for initializing the Sideband (SB) interface.<br>In this state:<br>• All new or pending sideband register access requests are treated as Unsupported Requests, with completions and credits returned to the Adapter.<br>• Any pending completions are discarded.<br>• Vendor Defined Messages are dropped or logged as errors.<br>• No data transmission occurs, ensuring the link starts from a known, stable condition. | **Transition to MBINIT:**<br>• SB pattern detection and `{SBINIT Out of Reset}` are successful.<br>• `{SBINIT done req}` and `{SBINIT done resp}` messages are exchanged.<br><br>**Transition to TRAINERROR:**<br>• Sideband pattern or message detection fails after 8 ms timeout.<br>• `{SBINIT done req}` was sent, but no `{SBINIT done resp}` received.<br>• Any pattern/handshake error during initialization process. |
| **MBINIT** | The MBINIT state is responsible for initializing the Mainband (MB) interface in Standard Package configurations.<br>In this state:<br>• The mainband link is initialized at the lowest supported data rate ($4\ \text{GT/s}$).<br>• Lane repair is not supported in Standard Package; instead, the state includes sub-states that:<br>  - Verify the functional integrity of all active lanes.<br>  - Perform width degradation if some lanes are found to be non-functional. | **Transition to MBTRAIN:**<br>• All required MB interface checks are completed successfully.<br>• Lane functionality has been verified.<br>• Width degradation (if any) has been applied successfully.<br><br>**Transition to TRAINERROR:**<br>• Lane integrity checks fail, and width degradation is not viable.<br>• Timeout during initialization. |
| **TRAINERROR** | The TRAINERROR state acts as a transitional recovery state for handling fatal and non-fatal errors, as well as any conditions requiring a return to the RESET state. It may be entered during initialization, training, or due to manual intervention (e.g., the "Start UCIe Link training" bit set when not in RESET). It is also used when transitioning from a Link Up to a Link Down condition. | **Transition to RESET:**<br>• All sideband transmissions have been completed.<br>• RDI not in LinkError. |

**Table 3-5: LTSM States Description (sheet 3 of 4)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **MBTRAIN** | The MBTRAIN state is responsible for training the Mainband (MB) and it is used to setup operational speed and perform clock to data centering. This state uses many different sub-states to perform all the required calibration and training as the D2C point tests.<br>UCIe Modules must enter each sub-state and the exit from each sub-state is coordinated between UCIe Module Partners through sideband handshakes.<br>If a particular action within a sub-state is not needed, the UCIe Module is permitted to exit the sub-state through the relevant sideband handshake without performing the described operations in that sub-state. | **Transition to LINKINIT:**<br>• All required MB interface checks and tests are completed successfully.<br>• When a UCIe Module has sent and received the `{MBTRAIN.LINKSPEED done resp}` sideband message, which is the last sub-state in the MBTRAIN if no errors are encountered in it.<br><br>**Transition to TRAINERROR:**<br>• If errors encountered during tests and width degrade can't be applied and after completing the Trainerror sideband handshake messages.<br>• If received an `{TRAINERROR Entry req}` sideband message.<br>• Timeout occurs during training in any sub-state. |
| **LINKINIT** | Devices enter this state once the MBINIT *(MBTRAIN)* is completed. This state is common for both Advanced and Standard Packages.<br>The LINKINIT is used to exchange die to die Adapter and to complete initial Link management messages before entering Active state on RDI. | **Transition to ACTIVE:**<br>• Physical layer initialization is complete, RDI is in Active state.<br><br>**Transition to TRAINERROR:**<br>• If the Trainerror sideband handshake messages are exchanged due to any errors.<br>• Timeout occurs during link initializing. |
| **ACTIVE** | The Active state is the state in which transactions are sent and received.<br>In this state, packets from upper layers can be exchanged between the two dies.<br>All data in this state is scrambled using the scrambler LFSR described in `MB_TX` chapter.<br>It is common for Advanced Package and Standard Package configurations. | **Transition to PHYRETRAIN:**<br>• If any trigger of the PHYRETRAIN entry triggers occurs and after completing the required RDI handshakes (Stallreq/ack handshake mechanism).<br><br>**Transition to TRAINERROR:**<br>• If the Trainerror sideband handshake messages are exchanged due to any errors on the Link. |

**Table 3-6: LTSM States Description (sheet 4 of 4)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **PHYRETRAIN** | The PHYRETRAIN State is used to begin the retrain flow for the Link during runtime.<br>A die can enter PHY retrain for a number of reasons, which are:<br>• **Adapter directed PHY retrain:** Adapter can direct the PHY to retrain for any reason it deems necessary.<br>• **PHY initiated PHY retrain:** Local PHY must initiate retrain on detecting a Valid framing error.<br>• **Remote die requested PHY retrain:** Local PHY must enter PHY retrain on receiving a request from the remote die. | **Transition to `MBTRAIN.TXSELFCAL`:**<br>• If the received resolved Retrain Encoding in the `{PHYRETRAIN.retrain start resp}` sideband message is `3'b001`.<br><br>**Transition to `MBTRAIN.SPEEDIDLE`:**<br>• If the received resolved Retrain Encoding in the `{PHYRETRAIN.retrain start resp}` sideband message is `3'b010`.<br><br>**Transition to `MBTRAIN.REPAIR`:**<br>• If the received resolved Retrain Encoding in the `{PHYRETRAIN.retrain start resp}` sideband message is `3'b100`.<br><br>**Transition to TRAINERROR:**<br>• If the Trainerror sideband handshake messages are exchanged due to any errors or timeout occurs. |

#### MBINIT States Description

**Table 3-7: MBINIT States Description (sheet 1 of 3)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **PARAM** | The `MBINIT.PARAM` state handles the exchange of configuration parameters between the UCIe Module and its Link Partner to ensure PHY compatibility before mainband training. Parameters include voltage swing, data rate, clock mode, clock phase, module ID, width mode (UCIe-A x32 / UCIe-S x8), and sideband feature extensions. | **Transition to `MBINIT.CAL`:**<br>• `{MBINIT.PARAM configuration resp}` is received correctly.<br>• All parameters are resolved successfully and are interoperable.<br><br>**Transition to TRAINERROR:**<br>• No response or timeout (within implementation-defined window).<br>• Parameters exchanged are incompatible or unsupported. |

**Table 3-8: MBINIT States Description (sheet 2 of 3)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **CAL** | The `MBINIT.CAL` state is used to perform mainband PHY calibration, including:<br>• Transmitter duty cycle correction<br>• Receiver offset and Vref calibration<br>• Other implementation-specific analog calibration steps | **Transition to `MBINIT.REPAIRCLK`:**<br>• UCIe Module receives `{MBINIT.CAL Done resp}` in response to its request, indicating both ends are ready to proceed.<br><br>**Transition to TRAINERROR:**<br>• Timeout waiting for `{MBINIT.CAL Done resp}`<br>• Sideband handshake failure<br>• Internal error or invalid calibration state detected |
| **REPAIRCLK** | The `MBINIT.REPAIRCLK` state is used to check the functional operation of the clock and track lanes at the lowest supported data rate for Standard Package configurations. No physical lane repair is performed; only verification is done. | **Transition to `MBINIT.REPAIRVAL`:**<br>• All three lanes (`RCKP_L`, `RCKN_L`, and `RTRK_L`) are successfully validated<br>• `{MBINIT.REPAIRCLK done req}` and `{done resp}` handshake is completed<br><br>**Transition to TRAINERROR:**<br>• Failure to detect valid patterns on any of the three lanes<br>• Timeout or sideband message error during request/response handshakes |
| **REPAIRVAL** | The `MBINIT.REPAIRVAL` state is used to functionally verify the Valid Lane (VLD) using a fixed pattern at the lowest supported data rate. No lane repair is performed in Standard Package; instead, the system checks that the Valid Lane operates correctly using a predefined pattern. | **Transition to `MBINIT.REVERSALMB`:**<br>• Valid Lane (`RVLD_L`) pattern is detected successfully<br>• `{done req}` and `{done resp}` handshake is completed<br><br>**Transition to TRAINERROR:**<br>• Failure in pattern detection on `RVLD_L`<br>• Any sideband communication failure or timeout during the sequence |
| **REVERSALMB** | The `MBINIT.REVERSALMB` state is used to detect whether lane reversal is needed based on per-lane data pattern matching. The UCIe Module verifies if the Data Lanes are routed correctly or reversed and applies reversal if required. This ensures that data is sampled on the correct physical lane regardless of routing. | **Transition to `MBINIT.REPAIRMB`:**<br>• `{done req}` and `{done resp}` handshake completed successfully after initial pattern test passed, or reversal applied, and test passed<br><br>**Transition to TRAINERROR:**<br>• If both original and reversed tests fail<br>• After completing the TRAINERROR handshake |

**Table 3-9: MBINIT States Description (sheet 3 of 3)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **REPAIRMB** | The `MBINIT.REPAIRMB` state is responsible for verifying the mainband data lanes for functional integrity, performing width degradation if required, and preparing the link for transition to MBTRAIN. This state is only entered after successful Lane Reversal detection and application. | **Transition to MBTRAIN:**<br>• Functional Lanes verified and width settled.<br><br>**Transition to TRAINERROR:**<br>• "Degrade not possible" sent or received. |

#### MBTRAIN States Description

**Table 3-10: MBTRAIN States Description (sheet 1 of 6)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **VALVREF** | Receiver reference voltage (Vref) to sample the incoming Valid is optimized in this state.<br>The data rate on the mainband continues to be at the lowest supported data rate ($4\ \text{GT/s}$).<br>All data Lanes must be held low during Valid Lane reference voltage training.<br>A pre-defined Receiver-initiated Data-to-Clock point test of 128 iterations of "VALTRAIN" Pattern is performed in this state which is `8'b11110000`.<br>Detection on a Receiver Lane is considered successful if "VALTRAIN" pattern detection errors are less than the set threshold.<br>LFSR has no impact in this state as the data lanes are disabled. | **Transition to `MBTRAIN.DATAVREF`:**<br>• If "VALTRAIN" pattern is detected successfully.<br>• `{end req}` and `{end resp}` handshake is completed.<br><br>**Transition to TRAINERROR:**<br>• If "VALTRAIN" pattern test failed and errors exceeded the set error threshold.<br>• After completing the TRAINERROR handshake.<br>• If timeout occurs. |

**Table 3-11: MBTRAIN States Description (sheet 2 of 6)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **DATAVREF** | Receiver reference voltage (Vref) to sample the incoming data is optimized in this state. The data rate on the UCIe Module mainband continues to be at the lowest supported data rate ($4\ \text{GT/s}$).<br>A pre-defined Receiver-initiated Data-to-Clock point test of 4K iterations of continuous mode LFSR Pattern is performed in this state.<br>The LFSR pattern on Data must be accompanied by correct Valid framing on the Valid Lane. | **Transition to `MBTRAIN.SPEEDIDLE`:**<br>• If LFSR pattern is detected successfully.<br>• `{end req}` and `{end resp}` handshake is completed.<br><br>**Transition to TRAINERROR:**<br>• If LFSR pattern test failed and errors exceeded the set error threshold.<br>• After completing the TRAINERROR handshake.<br>• If timeout occurs. |
| **SPEEDIDLE** | This is an electrical idle state to allow frequency change. | **Transition to `MBTRAIN.TXSELFCAL`:**<br>• `{done req}` and `{done resp}` handshake is completed.<br><br>**Transition to TRAINERROR:**<br>• If timeout occurs and after completing the TRAINERROR handshake. |
| **TXSELFCAL** | The UCIe Module calibrates its circuit parameters independent of the UCIe Module Partner. | **Transition to `MBTRAIN.RXCLKCAL`:**<br>• `{done req}` and `{done resp}` handshake is completed.<br><br>**Transition to TRAINERROR:**<br>• If timeout occurs and after completing the TRAINERROR handshake. |
| **RXCLKCAL** | This state is used by the Module when ready to perform calibration on its Clock receive path. | **Transition to `MBTRAIN.VALTRAINCENTER`:**<br>• When the required calibration (if any) is performed and `{done req}` and `{done resp}` handshake is completed.<br><br>**Transition to TRAINERROR:**<br>• If timeout occurs and after completing the TRAINERROR handshake. |

**Table 3-12: MBTRAIN States Description (sheet 3 of 6)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **VALTRAINCENTER** | The `MBTRAIN.VALTRAINCENTER` state is used to ensure the valid signal is functional, so valid to clock training is performed before the data Lane training.<br>The Receiver samples the pattern on Valid with the forwarded clock.<br>A pre-defined Transmitter-initiated Data-to-Clock point test of 128 iterations of "VALTRAIN" Pattern is performed in this state which is `8'b11110000`.<br>Detection on a Receiver Lane is considered successful if "VALTRAIN" pattern detection errors are less than the set threshold.<br>LFSR has no impact in this state as the data lanes are disabled. | **Transition to `MBTRAIN.VALTRAINVREF`:**<br>• If "VALTRAIN" pattern is detected successfully.<br>• `{done req}` and `{done resp}` handshake is completed.<br><br>**Transition to TRAINERROR:**<br>• If "VALTRAIN" pattern test failed and errors exceeded the set error threshold.<br>• If timeout occurs and after completing the TRAINERROR handshake. |

**Table 3-13: MBTRAIN States Description (sheet 4 of 6)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **VALTRAINVREF** | In this state, UCIe Module is permitted to optionally optimize the reference voltage (Vref) to sample the incoming Valid at the operating data rate.<br>A pre-defined Receiver-initiated Data-to-Clock point test of 128 iterations of "VALTRAIN" Pattern is performed in this state which is `8'b11110000`.<br>Detection on a Receiver Lane is considered successful if "VALTRAIN" pattern detection errors are less than the set threshold.<br>LFSR has no impact in this state as the data lanes are disabled. | **Transition to `MBTRAIN.DATATRAINCENTER1`:**<br>• If "VALTRAIN" pattern is detected successfully.<br>• `{end req}` and `{end resp}` handshake is completed.<br><br>**Transition to TRAINERROR:**<br>• If "VALTRAIN" pattern test failed and errors exceeded the set error threshold.<br>• After completing the TRAINERROR handshake.<br>• If timeout occurs. |
| **DATATRAINCENTER1** | In this state, the UCIe Module performs Data-to-Clock training (including valid). LFSR patterns must be used in this state.<br>A pre-defined Transmitter-initiated Data-to-Clock point test of 4K iterations of continuous mode LFSR Pattern is performed in this state.<br>The LFSR pattern on Data must be accompanied by correct Valid framing on the Valid Lane. | **Transition to `MBTRAIN.DATATRAINVREF`:**<br>• If LFSR pattern test succeeded.<br>• `{end req}` and `{end resp}` handshake is completed.<br><br>**Transition to TRAINERROR:**<br>• If LFSR pattern test failed and errors exceeded the set error threshold.<br>• After completing the TRAINERROR handshake.<br>• If timeout occurs. |

**Table 3-14: MBTRAIN States Description (sheet 5 of 6)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **DATATRAINVREF** | In this state, the UCIe Module is permitted to optionally optimize the reference voltage (Vref) on its data Receivers to optimize sampling of the incoming Data at the operating data rate.<br>A pre-defined Receiver-initiated Data-to-Clock point test of 4K iterations of continuous mode LFSR Pattern is performed in this state.<br>The LFSR pattern must be accompanied by Valid framing on the Valid Lane. | **Transition to `MBTRAIN.RXDESKEW`:**<br>• If LFSR pattern test succeeded.<br>• `{end req}` and `{end resp}` handshake is completed.<br><br>**Transition to TRAINERROR:**<br>• If LFSR pattern test failed and errors exceeded the set error threshold.<br>• After completing the TRAINERROR handshake.<br>• If timeout occurs. |
| **RXDESKEW** | The UCIe Module is permitted to optionally perform per Lane deskew on its Receivers to improve timing margin in this state.<br>A pre-defined Receiver-initiated Data-to-Clock point test of 4K iterations of continuous mode LFSR Pattern is performed in this state.<br>The LFSR pattern must be accompanied by Valid framing on the Valid Lane. | **Transition to `MBTRAIN.DATATRAINCENTER2`:**<br>• If LFSR pattern test succeeded.<br>• `{end req}` and `{end resp}` handshake is completed.<br><br>**Transition to TRAINERROR:**<br>• If LFSR pattern test failed and errors exceeded the set error threshold.<br>• After completing the TRAINERROR handshake.<br>• If timeout occurs. |
| **DATATRAINCENTER2** | This state is needed for the UCIe Module to recenter clock to aggregate data in case the UCIe Module Partner's Receiver performed a per Lane deskew.<br>A pre-defined Transmitter-initiated Data-to-Clock point test of 4K iterations of continuous mode LFSR Pattern is performed in this state.<br>The LFSR pattern must be accompanied by Valid framing on the Valid Lane. | **Transition to `MBTRAIN.LINKSPEED`:**<br>• If LFSR pattern test succeeded.<br>• `{end req}` and `{end resp}` handshake is completed.<br><br>**Transition to TRAINERROR:**<br>• If LFSR pattern test failed and errors exceeded the set error threshold.<br>• After completing the TRAINERROR handshake.<br>• If timeout occurs. |

**Table 3-15: MBTRAIN States Description (sheet 6 of 6)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **LINKSPEED** | The `MBTRAIN.LINKSPEED` state is used by the UCIe Module to check the Link stability at the operating data rate.<br>A pre-defined Transmitter-initiated Data-to-Clock point test of 4K iterations of continuous mode LFSR Pattern is performed in this state.<br>The LFSR pattern on Data must be accompanied by correct Valid framing on the Valid Lane.<br>The Receiver must be set up to perform per Lane comparison.<br>Detection on a Receiver Lane is considered successful if total error count is less than the set threshold. | **Transition to LINKINIT:**<br>• Triggered when the LFSR pattern test passes without errors.<br>• Also occurs after sending and receiving the `{MBTRAIN.LINKSPEED done resp}` sideband message.<br><br>**Transition to `MBTRAIN.SPEEDIDLE`:**<br>• Occurs if errors are detected and lanes cannot be further width-degraded (already degraded), requiring speed reduction.<br>• Also triggered after completing the SPEEDIDLE handshake sequence.<br><br>**Transition to `MBTRAIN.REPAIR`:**<br>• Initiated if errors occur and affected lanes can still be width degraded.<br>• Also triggered upon receiving `{MBTRAIN.LINKSPEED exit to repair resp}` in response to a repair request.<br><br>**Transition to TRAINERROR:**<br>• Initiated after the TRAINERROR handshake or if a timeout occurs. |
| **REPAIR** | This state can be entered from PHYRETRAIN or from `MBTRAIN.LINKSPEED`.<br>For Standard package, this state will be used for Link width degrade.<br>For a x16 Standard package, if the Lanes encountering errors are all contained within the set of Lane 0 through Lane 7 or Lane 8 through Lane 15, the width must be degraded to a x8 Link using the set of Lanes without errors (Lane 0...Lane 7 OR Lane 8...Lane 15). | **Transition to `MBTRAIN.TXSELFCAL`:**<br>• If a degrade is possible or if all Lanes are functional.<br>• If UCIe Module has sent and received the `{MBTRAIN.REPAIR end resp}` sideband message.<br><br>**Transition to TRAINERROR:**<br>• If a "Degrade not possible" encoding is sent or received in the `{MBTRAIN.REPAIR apply degrade req}` SB message, the UCIe Module must exit to TRAINERROR after performing its handshake.<br>• If timeout occurs. |

---

### 3.2. Controller

#### 3.2.1. RDI

The RDI module handles communication between the physical layer and adapter layer in UCIe protocol. It manages state transitions, error handling, and packet exchanges according to the protocol specifications.

The RDI module is responsible for:
1. **State Management:**
   * Implement RDI state machine that responds to Adapter requests
   * Handles states: Nop, Active, LinkReset, Retrain, Disable, and LinkError
2. **Handshake Protocols:**
   * Stall request/acknowledge handshake
   * Wake request/acknowledge handshake
   * Clock request/acknowledge handshake
3. **Error Handling:**
   * Detects and processes link errors
   * Manages timeout conditions
   * Handles internal errors and packet errors
4. **Packet Processing:**
   * Processes incoming RDI packets
   * Generates appropriate response packets
   * Validates packet contents

RDI Module has an interface with RDI Interface, Controller, LTSM, Mainband, Sideband Transmitter, and Sideband Receiver as shown in Figure 3-3:

> **[IMAGE DESCRIPTION: Figure 3-3: RDI Interface]**
> Block diagram of `RDI` with `lclk` and `sys_rst` at the top:
> * **Left (`RDI Interface`):**
>   * Outputs from RDI: `pl_stallreq`, `pl_wake_ack`, `pl_clk_req`, `pl_inband_pres`, `pl_phyinrecenter`, `pl_trainerror`, `pl_nferror`, `pl_cerror`, `pl_state_sts[3:0]`.
>   * Inputs to RDI: `lp_stallack`, `lp_wake_req`, `lp_clk_ack`, `lp_linkerror`, `lp_state_req[3:0]`.
> * **Right:**
>   * `Controller`: `internal_error` (input), `phy_retrain` (output), `rdi_packet_error` (output).
>   * `SB_TX`: `encoder_en_rdi` (output), `data_out_rdi[63:0]` (output).
>   * `LTSM`: `sb_exit_rdi` (output), `ltsm_timeout` (input), `cs[2:0]` (input).
>   * `SB_RX`: `clk_hs_start` (input), `rdi_en` (input), `data_in[61:0]` (input).
>   * `MB_TX`: `mb_tx_done` (input).
>   * `MB_RX`: `mb_rx_done` (input), `pl_error` (input).
> * **Bottom (`Configuration Space "UIRB"`):**
>   * Outputs from RDI: `mem_data[63:0]`, `mem_addr[23:0]`, `mem_wr_en`.

All parameters and signals of the RDI top module are fully described in Tables 3-16, 3-17, 3-18, and 3-19:

**Table 3-16: RDI Parameters**

| Parameters | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |
| `ADDR_WIDTH` | 24 |

**Table 3-17: RDI Signals Description (sheet 1 of 3)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `lclk` | Input | 1 | **From Interface:** Link clock signal. |
| `sys_rst` | Input | 1 | **From Interface:** Active-low asynchronous link reset signal. |
| `internal_error` | Input | 1 | **From Controller:** A signal that indicates an internal error condition detected within either the `decoder_SBRX`, `phy_module`, or `phy_module_partner`. |
| `cs` | Input | 3 | **From LTSM:** A state variable representing the current state of the main Link Training State Machine (LTSM). It is used to determine when the training sequence has completed. |
| `ltsm_timeout` | Input | 1 | **From LTSM:** Signal indicates that a timeout condition has occurred during the LTSM process without completing the required state transition. |
| `clk_hs_start` | Input | 1 | **From SB RX:** Signal asserted to initiate the clock handshake with the adapter layer, requesting transition to normal clock mode. |
| `rdi_en` | Input | 1 | **From SB RX:** Enable signal that activates `rdi_module` based on the decoded message type. |
| `data_in` | Input | `DATA_WIDTH-3` | **From SB RX:** Decoded and validated data input. |
| `mb_tx_done` | Input | 1 | **From MB TX:** A signal indicating that the Mainband Transmit (`MB_TX`) block has completed all pending operations in its pipeline and is ready to retrain. |
| `mb_rx_done` | Input | 1 | **From MB RX:** A signal indicating that the Mainband Receiver (`MB_RX`) block has completed all pending operations in its pipeline and is ready to retrain. |
| `pl_error` | Input | 1 | **From MB RX:** An indication from the Physical Layer to the Adapter that a framing-related error has been detected. This error is considered recoverable and triggers a transition to the RETRAIN state to re-establish link integrity. |

**Table 3-18: RDI Signals Description (sheet 2 of 3)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `lp_stallack` | Input | 1 | **From RDI Interface:** A signal from the Adapter to the Physical Layer indicating that the Flits have been aligned and transmission is stalled as requested. |
| `lp_wake_req` | Input | 1 | **From RDI Interface:** A request signal from the Adapter to the Physical Layer to disable clock gating on the Physical Layer's internal logic, effectively waking it up and enabling normal operation. |
| `lp_clk_ack` | Input | 1 | **From RDI Interface:** A response signal from the Adapter to the Physical Layer acknowledging that the clocks have been ungated and are now active. |
| `lp_linkerror` | Input | 1 | **From RDI Interface:** A signal from the Adapter to the Physical Layer indicating that a critical error has occurred, requiring the Link to transition to a Link Down state. |
| `lp_state_req` | Input | 4 | **From RDI Interface:** A 4-bit signal from the Adapter to the Physical Layer used to request a transition to a specific RDI state. |
| `pl_stallreq` | Output | 1 | **To RDI Interface:** A signal from the Physical Layer to the Adapter requesting it to align the Transmitter at a Flit boundary and stall further Flit transmissions. |
| `pl_wake_ack` | Output | 1 | **To RDI Interface:** A response signal from the Physical Layer to the Adapter acknowledging that its internal clocks have been ungated and normal operation has resumed. |
| `pl_clk_req` | Output | 1 | **To RDI Interface:** A request signal from the Physical Layer to the Adapter to disable clock gating on the Adapter's internal logic, enabling clocks and allowing normal operation. |
| `pl_inband_pres` | Output | 1 | **To RDI Interface:** A signal from the Physical Layer to the Adapter indicating that the Die-to-Die has completed training successfully and is ready for the RDI transition to the Active state. |
| `pl_phyinrecenter` | Output | 1 | **To RDI Interface:** A signal from the Physical Layer to the Adapter indicating that the Physical Layer is currently performing training or retraining procedures to re-establish or optimize link integrity. |

**Table 3-19: RDI Signals Description (sheet 3 of 3)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `pl_trainerror` | Output | 1 | **To RDI Interface:** A signal asserted by the Physical Layer indicates the occurrence of a fatal error during link training or operation. |
| `pl_nferror` | Output | 1 | **To RDI Interface:** A signal from the Physical Layer to the Adapter indicating that a non-fatal error has been detected. |
| `pl_cerror` | Output | 1 | **To RDI Interface:** A signal from the Physical Layer to the Adapter indicating that a correctable error has been detected. This error does not impact on the data path and does not require a link retrain. |
| `pl_state_sts` | Output | 4 | **To RDI Interface:** A 4-bit status signal from the Physical Layer to the Adapter indicating the current state of the RDI interface. |
| `mem_data` | Output | `DATA_WIDTH` | **To Configuration Space:** A data bus carrying the information to be written into the configuration space for system setup or control purposes. |
| `mem_addr` | Output | `ADDR_WIDTH` | **To Configuration Space:** The address specifying the location in configuration space where the data is to be written. |
| `mem_wr_en` | Output | 1 | **To Configuration Space:** A control signal that enables writing `mem_data` to the specified `mem_addr` in the configuration space when asserted. |
| `sb_exit_rdi` | Output | 1 | **To LTSM:** Signal indicating that all necessary sideband state transitions have completed, allowing the state machine to proceed to the next state. |
| `encoder_en_rdi` | Output | 1 | **To SB TX:** An enable signal that indicates data is valid and ready for transmission over the `SB_TX`. |
| `data_out_rdi` | Output | `DATA_WIDTH` | **To SB TX:** The sideband message data to be transmitted from the current die to the remote die over the `SB_TX`. |
| `rdi_packet_error` | Output | 1 | **To Controller:** A signal indicating that an error was detected in a received RDI sideband packet. |
| `phy_retrain` | Output | 1 | **To Controller:** A signal indicating that the RDI is currently in the RETRAIN state. It acts as a flag to the LTSM to initiate a transition into the RETRAIN state. |

#### RDI States Description

Description of RDI States is in Tables 3-20, 3-21, and 3-22:

**Table 3-20: RDI States Description (sheet 1 of 3)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **Reset** | The Reset state is a fundamental starting point for the Physical Layer in the UCIe link initialization process. It is entered upon de-assertion of the interface-level reset signal or as a result of transitions from the LinkReset, Disabled, LinkError, or L2 states.<br>In the Reset state:<br>• The Physical Layer is permitted to begin its internal initialization or training procedures.<br>• The `pl_state_sts` signal remains asserted to indicate the Physical Layer is in the Reset state.<br>• Exit from Reset is strictly controlled and can only occur after the Upper Layer (Adapter) explicitly requests a new state by changing the `lp_state_req` signal from NOP to a valid next-state encoding. | **Transition to Active:**<br>• Occurs when `lp_state_req` holds value NOP for at least one clock cycle while `pl_state_sts` indicates Reset, and then changes to Active.<br>• After successful completion of Active Entry handshakes, which vary by layer:<br>  - Physical Layer: Exchanged Active Response sideband messages.<br>  - Adapter Layer: Exchanged Active Status messages.<br><br>**Transition to LinkReset/Disabled:**<br>• When `lp_state_req` holds NOP for at least one cycle and then becomes LinkReset/Disabled.<br>• If remote Link partner explicitly requests this transition via a sideband message.<br><br>**Transition to LinkError:**<br>• An internal error condition that maps to LinkError.<br>• The assertion of the `lp_linkerror` signal by the Adapter.<br>• A remote LinkError request received through a sideband message. |
| **Active** | The Active state represents the normal operational mode of the UCIe Link, where data transfers take place over the mainband and sideband interfaces. All transmitters and receivers are fully enabled, clock gating is disabled, and Flit exchange is fully functional. | **Transition to Retrain:**<br>• `lp_state_req == Retrain`<br>• An internal retrain condition is detected while `pl_state_sts == Active`. |
| **Retrain** | The Retrain state is used to recover from link errors, or software-triggered resets. It allows the UCIe Link to re-establish synchronization and framing integrity without requiring a full LinkReset or disable. The Retrain mechanism ensures that errors can be corrected dynamically. | **Transition to Active:**<br>• Active Entry handshakes begin only after a $\text{NOP} \rightarrow \text{Active}$ transition is detected on `lp_state_req`.<br>• Transition completes once Active handshakes are exchanged between Physical Layers.<br><br>**Transition to LinkReset / Disabled:**<br>• If `lp_state_req == LinkReset` or `lp_state_req == Disabled` during Retrain. |

**Table 3-21: RDI States Description (sheet 2 of 3)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **Active** | *(Repeated in sheet 2 of source document)* The Active state represents the normal operational mode of the UCIe Link, where data transfers take place over the mainband and sideband interfaces. All transmitters and receivers are fully enabled, clock gating is disabled, and Flit exchange is fully functional. | **Transition to Retrain:**<br>• `lp_state_req == Retrain`<br>• An internal retrain condition is detected while `pl_state_sts == Active`. |
| **Retrain** | *(Repeated in sheet 2 of source document)* The Retrain state is used to recover from link errors, protocol-level issues, or software-triggered resets. It allows the UCIe Link to re-establish synchronization and framing integrity without requiring a full LinkReset or disable. The Retrain mechanism ensures that errors can be corrected dynamically, maintaining link robustness and reducing the need for full reinitialization. | **Transition to Active:**<br>• Active Entry handshakes begin only after a $\text{NOP} \rightarrow \text{Active}$ transition is detected on `lp_state_req`.<br>• Transition completes once Active handshakes are exchanged between Physical Layers.<br><br>**Transition to LinkReset / Disabled:**<br>• If `lp_state_req == LinkReset` or `lp_state_req == Disabled` during Retrain. |
| **LinkReset** | The LinkReset state serves as a mechanism to reset the UCIe Link and its connected devices, similar to the HotReset behavior in PCIe. It ensures that both Protocol Layer and Adapter stacks are cleanly reset while allowing for the coordinated propagation of reset requests across the interface. | **Transition to Reset:**<br>• A reset pin or internal reset condition is detected.<br>• `lp_state_req == Active` while `pl_state_sts == LinkReset` and all LinkReset operations are complete.<br><br>**Transition to Disabled:**<br>• `lp_state_req == Disabled`.<br>• An internal request to move to the Disabled state.<br><br>**Transition to LinkError:**<br>• An internal fatal error request.<br>• Assertion of `lp_linkerror` while `pl_state_sts == LinkReset`. |
| **Disabled** | The Disabled state is used to gracefully shut down the UCIe Link without requiring a full hardware reset. It is typically used when the Link is intentionally turned off due to software, protocol-level, or implementation-specific requests. | **Transition to Reset:**<br>• An internal reset event (e.g., a reset pin trigger).<br>• Observation of `lp_state_req == Active` while `pl_state_sts == Disabled`, after all cleanup actions are complete.<br><br>**Transition to LinkError:**<br>• An internal fatal error condition.<br>• Assertion of `lp_linkerror` while in the Disabled state. |

**Table 3-22: RDI States Description (sheet 3 of 3)**

| State | Description | Transition |
| :--- | :--- | :--- |
| **LinkError** | The LinkError state indicates a critical fault condition on the UCIe Link, typically caused by uncorrectable errors or explicit requests from the Adapter or remote Link partner. It is designed to isolate and halt Link activity until software or reset mechanisms resolve the issue. | **Transition to Reset:**<br>• Internal reset occurs (e.g., software clears error flags or reset pin is asserted).<br>• `lp_state_req == Active` and `lp_linkerror == 0` while in LinkError.<br>• Minimum 16 ms residency in LinkError is met.<br>• No internal condition prevents leaving LinkError. |

Based on the functional architecture of the RDI-based Physical and Adapter Layer interaction, several critical handshake mechanisms are implemented to ensure safe, synchronized, and protocol-compliant transitions during various operational states. These handshakes serve as synchronization points between the Adapter and the Physical Layer to manage clock gating, Flit transfer alignment, and state transitions.

The supported handshakes:
* **Stallreq/Ack Handshake:**
  * Used to gracefully halt Flit transfers at Flit boundaries during transitions from Active to Retrain, PM, LinkReset, or Disabled states.
  * It follows a 4-phase sequence:
    $$\text{pl\_stallreq}\uparrow \rightarrow \text{lp\_stallack}\uparrow \rightarrow \text{pl\_stallreq}\downarrow \rightarrow \text{lp\_stallack}\downarrow$$
  * Ensures Flit alignment and prevents protocol violations during link transitions.
* **Wake Req/Ack Handshake:**
  * Initiated by the Adapter via `lp_wake_req` to request clock ungating.
  * The PHY responds with `pl_wake_ack` once `clk` is ungated.
  * Used during transitions from clock-gated states (e.g., before `lp_state_req`, `lp_valid`, or `lp_irdy`).
  * Requires proper assertion timing and deassertion ordering to ensure safe operation.
* **Clock Req/Ack Handshake:**
  * Initiated by the PHY via `pl_clk_req` to ungate Adapter clocks.
  * The Adapter replies with `lp_clk_ack` when clocks are ready.
  * Mandatory before PHY-driven transitions (e.g., `pl_inband_pres`, or moving to LinkError/Active).
  * Requires proper edge spacing, ordered deassertion, and coordination with `pl_state_sts`.

---

#### 3.2.2. `Phy_Module`

The `Phy_Module` serves as the physical layer module controller responsible for initiating and managing communication with a remote die over the sideband link.

Its core responsibilities include:
1. **Sideband Message Transmission and Reception:**
   * Sends all required sideband request messages according to the current link training and management protocol.
   * Receives and validates response messages, ensuring the integrity and correctness of packet contents relevant to the various link states.
   * Monitors message exchanges across multiple finite state machines, including:
     * Link Training State Machine (LTSM)
     * Main Band Initialization FSM (MBINIT)
     * Main Band Training FSM (MBTRAIN)
2. **State Completion Signaling:**
   * Generates signals to indicate the completion of all necessary message exchanges for each state.
   * Coordinates state transitions based on successful message validation and timing requirements.
3. **Configuration Parameter Extraction and Memory Control:**
   * Extracts configuration parameters from incoming sideband messages.
   * Writes these parameters to the designated memory region in configuration space.
   * Controls memory access permissions and timing to ensure proper configuration updates.
4. **Mainband Test Initiation:**
   * Commands the Main Band (MB) subsystem to start relevant tests for each state of the link training and operation.
   * Manages test enabling signals to synchronize MB tests with sideband messaging sequences.
5. **Physical Layer Adaptation:**
   * Controls the Main Band transmitter behavior to:
     * Reverse lane polarity if required by link conditions.
     * Degrade link width adaptively to match the capabilities or status of the remote die.
   * Dynamically communicates the maximum supported link speed and manages speed degradation for compatibility or repair purposes.
6. **Mode Control for Decoder:**
   * Determines and signals the decoder of sideband transmitter decoder with mode based on the current operational state.
   * Enables the decoder to correctly interpret sideband messages during initialization and active state.
7. **Error Detection and Recovery:**
   * Detects packet errors and invalid message sequences during sideband exchanges.
   * Triggers link repair procedures or retraining sequences when error conditions are identified.
   * Maintains flags to manage speed degradation and repair requirements in a robust manner.

`Phy_Module` module has an interface with `Phy_Module_Partner`, `RDI`, `RDI_Interface`, Configuration Space, Mainband, Sideband, and LTSM as shown in Figure 3-4:

> **[IMAGE DESCRIPTION: Figure 3-4: Phy_Module Interface]**
> Block diagram of `PHY_Module` with `lclk` and `sys_rst` at the top:
> * **Left Side:**
>   * `Configuration Space "UIRB"` (Outputs): `mem_data[63:0]`, `mem_addr[23:0]`, `mem_wr_en`.
>   * `RDI` (Output): `module_error`.
>   * `MB_TX`: `end_mb` (input), `start_mb_m` (output), `lane_reverse` (output), `width_degrade[2:0]` (output).
>   * `MB_RX` (Output): `start_rx`.
>   * `RDI Interface` (Outputs): `pl_speedmode[2:0]`, `pl_lnk_cfg[2:0]`.
>   * `Module Partner` (Outputs): `max_speed[2:0]`, `retrain_encoding[2:0]`, `sb_exit_m`.
> * **Right Side:**
>   * `LTSM`: `cs[2:0]` (input), `mbinit_cs[2:0]` (input), `mbtrain_cs[3:0]` (input), `retrain_encoding_ltsm[2:0]` (output), `trainerror_hs_m` (output), `speed_idle_req_m` (output), `repair_req_m` (output), `sb_p_done` (output).
>   * `SB_RX`: `module_en` (input), `data_in[63:0]` (input), `pattern_detected` (input), `sb_o_detected` (input), `error` (input), `path_sel` (output).
>   * `SB_TX`: `ser_done` (input), `data_out_m[63:0]` (output), `encoder_en_m` (output), `sb_pattern` (output), `decoder_mode[1:0]` (output), `progress_stop` (output).

All parameters and signals of the `Phy_Module` top module are fully described in Tables 3-23, 3-24, 3-25, 3-26, and 3-27:

**Table 3-23: Phy_Module Parameters**

| Parameters | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |
| `ADDR_WIDTH` | 24 |

**Table 3-24: Phy_Module Signals Description (sheet 1 of 4)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `lclk` | Input | 1 | **From Interface:** Link clock signal. |
| `sys_rst` | Input | 1 | **From Interface:** Active-low link reset signal. |
| `cs` | Input | 3 | **From LTSM:** A state variable representing the current state of the main LTSM. |
| `mbinit_cs` | Input | 3 | **From LTSM:** A state variable representing the current sub-state of the MBINIT FSM. |
| `mbtrain_cs` | Input | 4 | **From LTSM:** A state variable representing the current sub-state of the MBTRAIN FSM. |
| `module_en` | Input | 1 | **From SB RX:** Enable signal that activates `phy_module` based on the decoded message type. |

**Table 3-25: Phy_Module Signals Description (sheet 2 of 4)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `data_in` | Input | `DATA_WIDTH` | **From SB RX:** Decoded and validated data input. |
| `pattern_detected` | Input | 1 | **From SB RX:** Flag asserted on detection of a fixed pattern twice synchronized to `lclk`. |
| `sb_o_detected` | Input | 1 | **From SB RX:** Flag asserted on detection of `SBINIT_out_of_reset` packet synchronized to `lclk`. |
| `error` | Input | 1 | **From SB RX:** A flag set when a parity error, message format error, or unrecognized message type is detected, indicating invalid data. |
| `ser_done` | Input | 1 | **From SB TX:** Signal indicating that all sideband transmissions have been successfully completed. |
| `end_mb` | Input | 1 | **From MB TX:** Signal indicating that the `MB_TX` block has completed the test related to the current state. |
| `retrain_encoding_ltsm` | Output | 3 | **To LTSM:** Encoding that indicates the target state to transition to from the RETRAIN state. |
| `trainerror_hs_m` | Output | 1 | **To LTSM:** Signal indicating that the handshake for entering the TRAINERROR state has completed. |
| `speed_idle_req_m` | Output | 1 | **To LTSM:** Signal that requests the LTSM to enter SPEEDIDLE state. |
| `repair_req_m` | Output | 1 | **To LTSM:** Signal that requests the LTSM to enter REPAIR state. |
| `sb_p_done` | Output | 1 | **To LTSM:** Signal indicating that all in-progress sideband packets have finished transmission before entering the RESET state. |
| `path_sel` | Output | 1 | **To SB RX:** Control signal used to demultiplex the output data from the Deserializer module. Based on its value, the data is routed either to the Pattern Detector block or the Asynchronous FIFO for further processing or storage. |

**Table 3-26: Phy_Module Signals Description (sheet 3 of 4)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `data_out_m` | Output | `DATA_WIDTH` | **To SB TX:** The sideband message data to be transmitted from the current die to the remote die over the `SB_TX`. |
| `encoder_en_m` | Output | 1 | **To SB TX:** An enable signal that indicates data is valid and ready for transmission over the `SB_TX`. |
| `sb_pattern` | Output | 1 | **To SB TX:** Control signal that triggers the `SB_TX` block to begin transmitting the SBINIT pattern or the `SBINIT_out_of_reset` message. |
| `decoder_mode` | Output | 2 | **To SB TX:** 2-bit signal indicates the current operation performed by the `decoder_SB_TX` module, based on current state. |
| `progress_stop` | Output | 1 | **To SB TX:** Control signal used to allow the completion of all in-progress sideband transmissions. |
| `module_error` | Output | 1 | **To RDI:** A signal that indicates an internal error detected within `phy_module`. |
| `start_rx` | Output | 1 | **To MB RX:** Signal used to trigger `MB_RX` to begin executing the test associated with the current state. |
| `start_mb_m` | Output | 1 | **To MB TX:** Signal used to trigger `MB_TX` to begin executing the test associated with the current state. |
| `lane_reverse` | Output | 1 | **To MB TX:** Signal that indicates `MB_TX` should reverse its lane ordering. |
| `width_degrade` | Output | 3 | **To MB TX:** A bus that indicates the currently active lane width for `MB_TX`. |
| `pl_speedmode` | Output | 3 | **To RDI Interface:** A bus that indicates the current operational link speed. |
| `pl_lnk_cfg` | Output | 3 | **To RDI Interface:** A bus that indicates the current link configuration negotiated by the Physical Layer. |

**Table 3-27: Phy_Module Signals Description (sheet 4 of 4)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `pl_lnk_cfg` | Output | 3 | *(Repeated from sheet 3)* **To RDI Interface:** A bus that indicates the current link configuration negotiated by the Physical Layer. |
| `max_speed` | Output | 3 | **To Phy_Module_Partner:** A bus that indicates the maximum link speed capability supported by the `phy_module`. |
| `retrain_encoding` | Output | 3 | **To Phy_Module_Partner:** A multi-bit bus that encodes the state that should follow the RETRAIN state, as determined by the outcome of the current test. |
| `sb_exit_m` | Output | 1 | **To Phy_Module_Partner:** Signal indicating that all necessary sideband state transitions for `phy_module` have completed, allowing the state machine to proceed to the next state. |
| `mem_data` | Output | `DATA_WIDTH` | **To Configuration Space:** A data bus carrying the information to be written into the configuration space for system setup or control purposes. |
| `mem_addr` | Output | `ADDR_WIDTH` | **To Configuration Space:** The address specifying the location in configuration space where the data is to be written. |
| `mem_wr_en` | Output | 1 | **To Configuration Space:** A control signal that enables writing `mem_data` to the specified `mem_addr` in the configuration space when asserted. |

---

#### 3.2.3. `Phy_Module_Partner`

This block in the local die is mainly responsible for receiving the Side-Band Messages requests from the remote die and transmitting back their responses.

It is considered the main controller in the LTSM states transition in nearly all its states except the `LINKINIT` and `ACTIVE` states where their transitions are controlled by the RDI.

It contributes with the Main-Band Transmitter (`MB_TX`) in any Receiver-initiated Data-to-Clock point tests at any state, where in this test, it receives a request from the remote die requesting to test its receiver lanes which are tested by receiving tests on them, so the Module Partner has to trigger the local die Main-Band Transmitter to enable its test pattern generators and start the test.

While it contributes with the Main-Band Receiver (`MB_RX`) in any Transmitter-initiated Data-to-Clock point tests at any state, where in this test, it receives a request from the remote die requesting to test its transmitter lanes which are tested by transmitting tests through them, so the Module Partner has to trigger the local die Main-Band Receiver to enable its test pattern comparators and be ready for the incoming test.

If a `{TRAINERROR Entry req}` Side-Band Message has been received at any time, this block will respond with the `{TRAINERROR Entry resp}` Side-Band Message at once and raise the `trainerror_hs_mp` to the LTSM triggering it to transition from the current state to `TRAINERROR` state.

##### Main Block Role in the PHY Layer of the UCIe Protocol:
* This block mainly interfaces with the Main-Band Receiver (`MB_RX`) as it is considered as a PHY Controller receiver which responds to the incoming requests most of the time.
* It is also responsible for the states transition in the LTSM by asserting the pulse signal `sb_exit_mp` which indicates that all the done or end handshakes of Module and Module Partner have finished successfully.
* This module is responsible for transmitting the different test results along in the Side-Band message at different states. It receives these results from the Main-Band Receiver (`MB_RX`) through the signals `valid_frame_error`, `detec_succ` and `faulty_lanes`.
* It is also responsible for extracting the maximum error threshold supported from the input Side-Band message and passing it to the Main-Band Receiver through the signal `error_threshold` to use this error threshold in detecting the success of the input test where this happens if the total error count is less than the set error threshold.
* It is responsible for comparing the input local die data rate coming from the Controller Module Block in signal `max_speed` with that of the remote die coming through the Side-Band Message `{MBINIT.PARAM configuration req}`, then sends back the minimum between them through the Side-Band Message `{MBINIT.PARAM configuration resp}` in order for both dies to work on it.
* Its only interface with the Main-Band Transmitter (`MB_TX`) is through the signals `start_mb_mp` which triggers the `MB_TX` to start sending the pattern test determined for the current state, and `end_mb` which is an input it waits on and indicates that the `MB_TX` has finished transmitting the test in order to further complete exchanging the rest of the Side-Band Messages.
* For the `MB_RX`, it extracts the active lanes encoding from the input Side-Band Messages `{MBINIT.REPAIRMB apply degrade req}` or `{MBTRAIN.REPAIR Apply degrade req}` and bypasses it to the `MB_RX` to be applied on its receiver lanes.
* It also triggers the `MB_RX` to be ready to receive the test by asserting the signal `test_resp_mp` to allow the `MB_RX` to start and enable its comparison circuits.
* This module plays an important role in comparing the incoming Retrain Encoding through the Side-Band message `{PHYRETRAIN.retrain start req}` from the remote die (Die 1) with its local die (Die 0) Retrain Encoding coming from the Controller Module Block in signal `retrain_encoding`, then returns back the resolved Retrain Encoding through the Side-Band Message `{PHYRETRAIN.retrain start resp}` based on the following table which is taken from the UCIe specs document which is necessary for exiting from the `PHYRETRAIN` state to either one of the three states: `TXSELFCAL`, `REPAIR` or `SPEEDIDLE`:

**Figure 3-5: Retrain Exit State Resolution**

| Retrain reg Condition (Die 0) | Retrain reg Condition (Die 1) | Retrain Request Encoding (Die 0) | Retrain Request Encoding (Die 1) | Resolved State Encoding (Die 0) | Resolved State Encoding (Die 1) | Exit (Both Dies) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| No Lane Errors | No Lane Errors | `001b` | `001b` | `001b` | `001b` | `MBTRAIN.TXSELFCAL` |
| No Lane Errors | Repair | `001b` | `100b` | `100b` | `100b` | `MBTRAIN.REPAIR` |
| No Lane Errors | Speed Degrade | `001b` | `010b` | `010b` | `010b` | `MBTRAIN.SPEEDIDLE` |
| Repair | No Lane Errors | `100b` | `001b` | `100b` | `100b` | `MBTRAIN.REPAIR` |
| Repair | Repair | `100b` | `100b` | `100b` | `100b` | `MBTRAIN.REPAIR` |
| Repair | Speed Degrade | `100b` | `010b` | `010b` | `010b` | `MBTRAIN.SPEEDIDLE` |
| Speed Degrade | No Lane Errors | `010b` | `001b` | `010b` | `010b` | `MBTRAIN.SPEEDIDLE` |
| Speed Degrade | Repair | `010b` | `100b` | `010b` | `010b` | `MBTRAIN.SPEEDIDLE` |
| Speed Degrade | Speed Degrade | `010b` | `010b` | `010b` | `010b` | `MBTRAIN.SPEEDIDLE` |

Figure 3-6 shows the overall top architecture of the Module Partner as a black box with only its interface inputs/outputs signals with the outside world:

> **[IMAGE DESCRIPTION: Figure 3-6: PHY Module Partner Interface]**
> Block diagram of `Module Partner` with `lclk` and `sys_rst` at the bottom:
> * **Left Side:**
>   * `MB_TX`: `end_mb` (input), `start_mb_mp` (output).
>   * `MB_RX`: `valid_frame_error` (input), `detec_succ` (input), `faulty_lanes[15:0]` (input), `comparison_done` (input), `error_threshold[15:0]` (output), `width_degrade_mp[2:0]` (output), `width_update` (output), `test_resp_mp` (output).
>   * `Controller Module`: `retrain_encoding[2:0]` (input), `sb_exit_m` (input), `max_speed[2:0]` (input), `trainerror_flag` (output).
> * **Right Side:**
>   * `SB_RX`: `module_partner_en` (input), `data_in[63:0]` (input).
>   * `Controller Arbiter`: `data_out_mp[63:0]` (output), `encoder_en_mp` (output).
>   * `LTSM`: `speed_idle_req_mp` (output), `repair_req_mp` (output), `sb_exit_mp` (output), `trainerror_hs_mp` (output), `cs[2:0]` (input), `mbinit_cs[2:0]` (input), `mbtrain_cs[3:0]` (input).

All parameters and signals of the `Phy_Module_Partner` top module are fully described in Tables 3-28, 3-29, and 3-30:

**Table 3-28: Phy_Module_Partner Parameters**

| Parameters | Width | Description |
| :--- | :--- | :--- |
| `DATA_WIDTH` | 64 | Defines the data bus width of input and output Side-Band message from the Module Partner Block. |

**Table 3-29: Phy_Module_Partner Signals Description (sheet 1 of 2)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `lclk` | Input | 1 | System clock domain signal. |
| `sys_rst` | Input | 1 | Asynchronous active-low reset synchronized with the `lclk` domain. |
| `module_partner_en` | Input | 1 | From `SB_RX` Decoder Block and indicates that there's an input data dedicated to the Module Partner. |
| `data_in` | Input | Parametrized (`DATA_WIDTH`) | From `SB_RX` Decoder Block and indicates the input data SB msg. |
| `cs` | Input | 3 | From LTSM and indicates the current state of LTSM main states. |
| `mbinit_cs` | Input | 3 | From LTSM and indicates the current sub-state of MBINIT. |
| `mbtrain_cs` | Input | 4 | From LTSM and indicates the current sub-state of MBTRAIN. |
| `end_mb` | Input | 1 | From `MB_TX` and indicates that it had finished transmitting the test. |
| `valid_frame_error` | Input | 1 | From `MB_RX` and indicates that there's an error detected during the VALTRAIN pattern test. |
| `detec_succ` | Input | 1 | From `MB_RX` and indicates that the VALTRAIN pattern test has passed successfully with no errors. |
| `faulty_lanes` | Input | 16 | From `MB_RX` and indicates if lanes in Per-Lane ID or LFSR tests passed or not. |
| `comparison_done` | Input | 1 | From `MB_RX` and when asserted it indicates that the `faulty_lanes` signal has a valid value. |
| `sb_exit_m` | Input | 1 | A signal from the Controller Module Block and determines if it has finished the SB msgs handshakes or not in order for the Module Partner to assert its `sb_exit_mp` if this signal is found asserted or to wait on it till it got asserted. |
| `retrain_encoding_m` | Input | 3 | From Controller Module Block indicating the local die retrain encoding. |
| `max_speed` | Input | 3 | From Controller Module Block indicating the local die data rate. |
| `sb_exit_mp` | Output | 1 | A signal going to the LTSM after both Module & Module Partner finishing their done SB msgs handshakes to allow states transition in LTSM. |

**Table 3-30: Phy_Module_Partner Signals Description (sheet 2 of 2)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `trainerror_hs_mp` | Output | 1 | To LTSM to transition to TRAINERROR state after completing its entry SB msgs handshake. |
| `trainerror_flag` | Output | 1 | To Module Block to make it start the trainerror entry handshake and it indicates if a wrong or unexpected or supposed msg has been sent to the Module Partner. |
| `error_threshold` | Output | 16 | To `MB_RX` and determines the receiver error threshold. |
| `start_mb_mp` | Output | 1 | To `MB_TX` to trigger it to start any test at different states. |
| `width_degrade_mp` | Output | 3 | To `MB_RX` and indicates the local die receiver active logical lanes encoding. |
| `width_update` | Output | 1 | A pulse signal to `MB_RX` to indicate that the `width_degrade_mp` signal has a valid encoding to register it. |
| `data_out_mp` | Output | Parametrized (`DATA_WIDTH`) | To Controller Arbiter and holds the SB msg that will be sent through the `SB_TX` from the local die to the remote die. |
| `encoder_en_mp` | Output | 1 | To Controller Arbiter to indicate that the Module Partner wants to send a valid msg in `data_out_mp` data bus signal. |
| `speed_idle_req_mp` | Output | 1 | To LTSM to transition to SPEEDIDLE state after completing the handshake. |
| `repair_req_mp` | Output | 1 | To LTSM to transition to REPAIR state after completing the handshake. |
| `test_resp_mp` | Output | 1 | A pulse signal going to the `MB_RX` to make it know that a test has started and it will be receiving it soon. |

---

#### 3.2.4. Controller Arbiter

##### Block Functionality
The Controller Arbiter serves as the Central Interface between the Controller's sub-modules—`Phy_Module`, `Module_Partner`, and `RDI_Module`. It handles write requests to the SBTX Asynchronous FIFO, coordinating with the priority encoder inside the SBTX block to manage message delivery into the FIFO. In addition to arbitration, the Controller Arbiter also functions as an Information Insertion Entity, responsible for appending common message fields such as Source ID, Destination ID, and computing control and data parity bits. This design promotes hardware reuse, as the parity bits are generated using shared XOR logic rather than being redundantly computed by each sub-module.

This architectural decision results in a two-level arbitration structure: one arbiter within the Controller and another within the SBTX block. The Controller Arbiter is implemented as a finite state machine (FSM), with dedicated states for each sub-module. Crucially, it remains in the state corresponding to a requesting module until it completes transmission of both the message header and, if present, the message data phase—ensuring proper serialization and transmission sequencing of multi-phase messages.

> **[IMAGE DESCRIPTION: Figure 3-7: Two Level Arbitration]**
> Two-stage arbitration block diagram:
> * **Stage 1 (`Controller Arbiter`):** Receives `Data[63:0]` and `En` from `Phy_Module`, `Module_Partner`, and `RDI_Module`, as well as `PHY_Resend_Req` from the Priority Encoder. Outputs `PHY_Data_Marker`, `PHY_En`, and `PHY_Data[63:0]` to the Priority Encoder.
> * **Stage 2 (`Priority Encoder`):** Arbitrates between `Controller Arbiter` outputs and `Decoder` outputs (`D2D_Data_Marker`, `D2D_Comp_Marker`, `D2D_En`, `D2D_Data[63:0]`), generating `D2D_Resend_Req` back to Decoder and `PHY_Resend_Req` back to Controller Arbiter. Outputs `Comp_Marker`, `Data_Marker`, `D2D_PHY_Marker`, `FIFO_WR_En`, and `FIFO_Data[63:0]` to `Gray Async FIFO`.

---

### 3.3. Sideband "SB"

#### 3.3.1. Sideband Transmitter "SB_TX"

##### Block Functionality
The Sideband Transmitter (SBTX) serves as the transmission endpoint of the system's control path, dedicated to handling configuration and management traffic between dies. It plays a critical role in ensuring correct protocol behavior throughout both the Bring-Up and operational phases. Operating across two asynchronous clock domains, the SBTX is architected to reliably serialize and forward system messages while maintaining robust synchronization, protocol integrity, and system responsiveness.

**Functional Summary:**
* **Bring-Up Pattern Generation:**
  Generates the SBINIT pattern and continuously transmits the `"SBINIT_out_of_Reset"` sideband message until successful handshake with the remote die.
* **Safe Handling During Initialization:**
  Detects Remote Register Access Requests (RARs) during reset or SBINIT phases and responds with Unsupported Request (UR) completions, preserving credit flow integrity.
* **Message Validation and Error Reporting:**
  Receives messages from the D2D layer, performs parity checks, and either triggers the RDI's corrective path or proceeds with message decoding.
* **Message Classification and Dispatch:**
  Differentiates between remote messages (forwarded to FIFO for SB transmission) and local RARs (serviced through direct interaction with the configuration space—UIRB).
* **Priority-Based Ingress Arbitration:**
  Utilizes a Priority Encoder to manage message insertion into the FIFO, resolving contention between messages from the Controller and D2D layer.
* **Credit Management System:**
  Tracks and returns credits for D2D messages only, maintaining credit discipline exclusively between the D2D layer and SBTX, while excluding Controller traffic from the credit flow.

##### Top Architecture

> **[IMAGE DESCRIPTION: Figure 3-8: Side Band Transmitter Top Architecture]**
> Block diagram of `SBTX` split into two clock domains:
> * **LCLK Domain (Blue blocks):** `D2D_Data_Integrity` (receives `lp_cfg[31:0]`, `lp_cfg_vld`, outputs `UIE` and feeds `Sync FIFO`), `Decoder` (reads from `Sync FIFO`, interfaces with `UIRB_Addr[23:0]`, `UIRB_BE[7:0]`, `UIRB_RD_EN`, `UIRB_WR_EN`, `UIRB_Resp[63:0]`, `UIRB_Done`, `Progress_Stop`, `Comp_Vld`, and outputs via a Demux to `Comp_Msg[63:0]`, `UIRB_Data[63:0]`, and `Priority Encoder`), `Priority Encoder` (arbitrates between `Decoder` and Controller's `Encoder_Msg[63:0]`, `Encoder_Msg_Valid`, `PHY_Data_Marker`, outputs `PHY_Resend_Req` and writes to `Asyn FIFO`), and `Credits Handler` (outputs `pl_cfg_crd`, receives synchronized pulses from `Asyn FIFO`).
> * **CDC Synchronizers:** `Gray_Sync` (synchronizes `State[1:0]`), `Level_Sync` (synchronizes `Send_Pattern`), `Asyn FIFO` (transfers 64-bit messages from LCLK to SB_CLK), and two `Pulse_Sync` blocks (synchronizing FIFO read flags to `Credits Handler` and `Ser_Done` to Controller).
> * **SB_CLK Domain (Pink blocks):** `TX FSM` (coupled with `Timer_1ms`, receives `Pattern_Detected`, outputs `Pattern_Cycle_Done` and drives `Clock Generator` $\rightarrow$ `SBTX_CLK`, `Pattern Generator`, and `Serializer`), `Mux` selecting between `Pattern Generator` and `Serializer` to drive `SBTX_DATA`, and `Timer_32` / `Timer_64` triggered via an OR gate from `Pattern Generator` and `Serializer`.

The SBTX module comprises multiple sub-blocks, with some operating in the LCLK domain and others in the SB CLK domain:
* **LCLK Domain sub-blocks:**
  * `D2D_Data_Integrity`
  * Synchronous FIFO
  * `Decoder`
  * `Priority_Encoder`
  * Credits Handler
* **SB CLK Domain sub-blocks:**
  * TX FSM
  * SB CLK & Data Lanes Handler
* **Bridge:** Gray Asynchronous FIFO.

##### Signals Interface

> **[IMAGE DESCRIPTION: Figure 3-9: Side Band Transmitter Signals Interface]**
> Pinout block diagram of `SB_TX` divided into LCLK domain (left, blue) and SB_CLK domain (right, pink), with `lclk`, `sys_rst`, `sb_clk`, `sb_sys_rst` at the top:
> * **Left (`Controller`):** `PHY_Resend_Req` (out), `UIE` (out), `Ser_Done` (out), `State[1:0]` (in), `Send_Pattern` (in), `Progress_Stop` (in), `Encoder_Msg_Valid` (in), `Encoder_Msg[63:0]` (in), `PHY_Data_Marker` (in).
> * **Bottom (`RDI Interface`):** `pl_cfg_crd` (out), `lp_cfg[31:0]` (in), `lp_cfg_vld` (in).
> * **Right (`Configuration Space "UIRB"`):** `UIRB_RD_EN` (out), `UIRB_WR_EN` (out), `UIRB_Addr[23:0]` (out), `UIRB_Data[63:0]` (out), `UIRB_BE[7:0]` (out), `UIRB_Done` (in), `UIRB_Resp[63:0]` (in).
> * **Right (`UCIE Link`):** `SBTX_CLK` (out), `SBTX_DATA` (out).
> * **Right (`SB_RX`):** `Comp_Vld` (out), `Comp_Msg[63:0]` (out), `Pattern_Detected` (in), `Pattern_Cycle_Done` (out).

**Table 3-31: SBTX Parameters**

| Parameter | Width |
| :--- | :--- |
| `NC` | 32 |
| `DATA_WIDTH` | 64 |
| `ADDR_LENGTH` | 24 |
| `BE_LENGTH` | 8 |
| `STATE_WIDTH` | 2 |

**Table 3-32: SBTX Top Level Interface Signals (sheet 1 of 2)**

| Source / Destination | Signal | Direction | Width | Description |
| :--- | :--- | :--- | :--- | :--- |
| **UCIe Link** | `SBTX_CLK` | Output | 1 | Strobe that is accompanied with Data or Pattern serialized on `SBTX_DATA` lane. *(Note: descriptions for CLK/DATA are swapped in original table text)* |
| **UCIe Link** | `SBTX_DATA` | Output | 1 | Data & Pattern are serialized on this lane to the Die Partner. |
| **RDI Interface** | `lp_cfg` *(Pl_cfg)* | Input | `NC` | Represents one of the (2 or 4) phases of the D2D Message. |
| **RDI Interface** | `lp_cfg_vld` *(Pl_cfg_vld)* | Input | 1 | When asserted, the data on the `lp_cfg` bus is valid. |
| **RDI Interface** | `pl_cfg_crd` *(Pl_cfg_crd)* | Output | 1 | When asserted, one credit returned to the D2D layer. |

**Table 3-33: SBTX Top Level Interface Signals (sheet 2 of 2)**

| Source / Destination | Signal | Direction | Width | Description |
| :--- | :--- | :--- | :--- | :--- |
| **Configuration Space "UIRB"** | `UIRB_RD_EN` | Output | 1 | The RAR is a Read request. |
| **Configuration Space "UIRB"** | `UIRB_WR_EN` | Output | 1 | The RAR is a Write request. |
| **Configuration Space "UIRB"** | `UIRB_Addr` | Output | `ADDR_LENGTH` | The address of the register in the UIRB. |
| **Configuration Space "UIRB"** | `UIRB_Data` | Output | `DATA_WIDTH` | Data to be written in the Register specified by the address bus in the UIRB when the RAR is a write request. |
| **Configuration Space "UIRB"** | `UIRB_BE` | Output | `BE_LENGTH` | The Bytes to be Written in the Register from the forwarded 8 Bytes (Bit Masking). |
| **Configuration Space "UIRB"** | `UIRB_Done` | Input | 1 | The Write/Read operation is done. |
| **Configuration Space "UIRB"** | `UIRB_Resp` | Input | `DATA_WIDTH` | The Read Data from the Register specified by the address bus in the UIRB when the RAR is a Read request. |

**Table 3-34: SBTX Inter-Module signals (sheet 1 of 2)**

| Source / Destination | Signal | Direction | Width | Description |
| :--- | :--- | :--- | :--- | :--- |
| **SBRX** | `Comp_vld` | Output | 1 | When asserted, the Message on the `Comp_Mess` bus is valid. |
| **SBRX** | `Comp_Mess` | Output | `DATA_WIDTH` | Completion Message for the local RAR (Register Access Requests). |
| **SBRX** | `Pattern_Cycle_Done` | Output | 1 | It indicates that the 4 iterations sent after detecting the pattern on the Receiver Lane were successfully completed. |
| **SBRX** | `Pattern_Detected` | Input | 1 | Indicates that the pattern sent by the Die partner was detected twice on the Receiver Lane. |
| **Controller** | `PHY_Resend_Req` | Output | 1 | Signal indicates that the Controller should resend its message again as the `Priority_Encoder` is currently handling the Decoder. |
| **Controller** | `Ser_Done` | Output | 1 | When asserted, it means that the FIFO is empty, and the last message is successfully serialized. |

**Table 3-35: SBTX Inter-Module signals (sheet 2 of 2)**

| Source / Destination | Signal | Direction | Width | Description |
| :--- | :--- | :--- | :--- | :--- |
| **Controller** | `UIE` | Output | 1 | When asserted, it means that a control or data parity error was detected in the D2D Message on RDI Interface. |
| **Controller** | `State` | Input | `STATE_WIDTH` | LTSM State Encodings relevant to SBTX Operation. |
| **Controller** | `Send_Pattern` | Input | 1 | When asserted, the pattern is transmitted continuously until it is detected by the remote side; it is then sent four additional times, after which the `"SBINIT out of Reset"` message is transmitted repeatedly until this signal is de-asserted. |
| **Controller** | `Progress_Stop` | Input | 1 | When asserted, this signal instructs the SBTX to halt reception and writing of messages from the Decoder, allowing the FIFO to drain in preparation for a safe transition from the ACTIVE state to a PHY training state. |
| **Controller** | `PHY_Data_Marker` | Input | 1 | When asserted, it means that the Controller Message is of type Data (has Data part). |
| **Controller** | `Encoder_Mess` | Input | `DATA_WIDTH` | The Controller Message. |
| **Controller** | `Encoder_Mess_Valid` | Input | 1 | When asserted, the Controller is requesting to write a message in the Async. FIFO. |

##### Detailed Architecture

> **[IMAGE DESCRIPTION: Figure 3-10: Side Band Transmitter LCLK Domain Architecture]**
> Detailed schematic of the `LCLK` domain in `SB_TX`:
> * `D2D_Data_Integrity` receives `lp_cfg[31:0]` and `lp_cfg_vld`, outputting `Message_Info[4:0]`, `Wr_En`, `UIE`, and `Interface_Mess[63:0]` into synchronous `FIFO`.
> * `Decoder` reads `FIFO_Out[63:0]`, `Empty-Flag`, `Message_Info[3:0]`, and `rd_ack` from `FIFO` (controlling `RD_EN`), receives `Progress_Stop`, `State[1:0]`, `UIRB_Done`, `UIRB_Resp[63:0]`, and drives `UIRB_RD_EN`, `UIRB_WR_EN`, `UIRB_Addr[23:0]`, `Data_Marker_D2D`, `Comp_Marker_D2D`, `Sel[1:0]`, and `Output_Mess[63:0]`.
> * A `Demux` controlled by `Sel[1:0]` routes `Output_Mess[63:0]` to `D2D_Data[63:0]`, `UIRB_Data[63:0]`, or `Comp_Mess[63:0]`.
> * `Priority Encoder` receives `D2D_Data[63:0]`, `Data_Marker_D2D`, `Comp_Marker_D2D`, `D2D_En` from the Decoder path, and `Data_Marker_PHY`, `Encoder_Message[63:0]`, `Encoder_Mess_Valid` from Controller, outputting `PHY_Resend_Req` and driving `Data[63:0]`, `Wr_En`, `Data_Marker`, `D2D_PHY_Marker`, and `Comp_Marker` into the `SB TX FIFO` (Async FIFO write side).
> * `Gray_Sync` synchronizes `State[1:0]` across to the SB_CLK domain.
> * `Credits_Handler` receives `Sel[1]`, `UIE`, and synchronized pulses from `Pulse_Sync` (driven by `D2D_PHY_Marker`, `Data_Marker`, `Comp_Marker` on the read side of Async FIFO) to generate `pl_cfg_crd`.

> **[IMAGE DESCRIPTION: Figure 3-11: Side Band Transmitter SB_CLK domain Architecture.]**
> Detailed schematic of the `SB_CLK` domain in `SB_TX`:
> * `Level_Sync` synchronizes `Send_Pattern` from Controller.
> * `TX_FSM` receives `OPCODE[1:0]` (from `Gray_Sync`), `Send_Pattern` (from `Level_Sync`), `Pattern_Received` (from Controller/SBRX), `Empty_Flag` and `Data_Marker` (from `SB TX FIFO`), `Alarm` (from `Timer_1ms`), `pattern_alarm`, `alarm_32` (from `Timer_32`), and `alarm_64` (from `Timer_64`).
> * `TX_FSM` outputs `FIFO_RD`, `Start` (to `Timer_1ms`), `Patt_Gen_En`, `Ser_En`, `Out_Reset`, `Pattern_Cycle_Done`, and `Ser_Done`.
> * `Patt_Gen_En` and `Ser_En` feed an OR gate (`Enable`) into `CLK_Generator` to output `SBTX_CLK`.
> * `FIFO_RD` and `Out_Reset` feed an OR gate (`Load`) into `Serializer`.
> * A `Mux` controlled by `Send_Pattern` selects between `Data[63:0]` (from Async FIFO) and `SBINIT_Out_of_Reset` to feed `Loaded_Data` into `Serializer`.
> * A `Mux` controlled by `Patt_Gen_En` selects between `Pattern` (from `Pattern_Generator`) and `Serialized_Data` (from `Serializer`) to drive `SBTX_DATA`.
> * Both `Pattern_Generator` and `Serializer` feed an OR gate (`start_64`) into `Timer_64`, whose `alarm_64` output triggers `start_32` into `Timer_32`.

Figure 3-10 and Figure 3-11 show all the Modules constituting the Side Band Transmitter Submodules and all the Connections between them, and the upcoming section describes each Module separately in great detail.

---

##### Submodules Description

###### 3.3.1.1. Decoder

**Block Functionality:**
Decoder is one of the most critical components in the SBTX LCLK domain, effectively acting as the control unit for data flow within this domain. Its functionality can be summarized as follows:
* It processes incoming messages, distinguishing between local and remote types.
* For local register access requests (RARs), it interfaces with the UIRB to handle read and write operations targeting the configuration space. It waits for the corresponding response and, once received, formats a completion message, which is forwarded to the SBRX for transmission to the D2D layer via the RDI interface.
* If the message is remote, the Decoder interacts with the priority encoder to enqueue the message into a FIFO, preparing it for serialization on the SB link and subsequent transmission to the partner die.
* In the RESET or SBINIT states, it also processes messages from the Sync. FIFO. In this case, the Decoder:
  * Releases a credit to maintain credit system integrity.
  * Sends a completion message for remote RARs, indicating an Unsupported Request, as specified by the protocol.

**Dedicated Formatting Function:**
Since completion messages may vary in format such as without data, with 32-bit data, or with 64-bit data, the Decoder includes a dedicated Formatting Function that generates the appropriate completion message based on its type and the current state.

**Decoder's Role in Credit Management:**
In addition, the Decoder contributes to the credit system by asserting specific signals to release credits in cases of local RAR completions and Unsupported Requests, ensuring smooth message handling and protocol compliance.

**Block Architecture:**

> **[IMAGE DESCRIPTION: Figure 3-12: SBTX Decoder Architecture]**
> Block diagram of `Decoder`:
> * **Top:** `rd_en` (output), `Progress_Stop` (input), `state[1:0]` (input).
> * **Left Inputs:** `FIFO_Out[63:0]`, `Empty-Flag`, `Message_Info[3:0]`, `rd_ack`, `D2D_Resend_Req`.
> * **Right:** `Output_Mess[63:0]` (output), `UIRB_Done` (input), `UIRB_Resp[63:0]` (input), `Comp_Marker_D2D` (output), `Data_Marker_D2D` (output), `Sel[1:0]` (output), `UR_Credit` (output).
> * **Bottom Outputs:** `UIRB_RD_EN`, `UIRB_Addr[23:0]`, `UIRB_WR_EN`.

**Block Signals, Parameters & Configurability:**

**Table 3-36: SBTX Decoder Parameters**

| Parameter | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |
| `INFO_WIDTH` | 4 |
| `SEL_WIDTH` | 2 |

**Table 3-37: SBTX Decoder Interface**

| Signal | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `Rd_en` | Output | 1 | The Decoder asserts it to read the D2D messages from the Sync. FIFO. |
| `FIFO_Out` | Input | `DATA_WIDTH` | D2D messages to be processed by the Decoder. |
| `Empty_Flag` | Input | 1 | Indicates that there are no current messages from the D2D saved in Sync. FIFO. |
| `Mess_Info` | Input | `INFO_WIDTH` | Information bits about the nature of the D2D message. |
| `Rd_ack` | Input | 1 | When asserted, it confirms that the message was read from Sync. FIFO. |
| `Output_Mess` | Output | `DATA_WIDTH` | Message output by the Decoder whose destination is defined by the `Sel` bus. |
| `UR_Credit` | Output | 1 | Asserted to indicate that an UR request was handled and should be utilized by the Credits system. |
| `Sel` | Output | `SEL_WIDTH` | Selection signal for the de-mux to decide the destination of the output data of the decoder. |
| `Comp_Marker_D2D` | Output | 1 | The current D2D processed message is a completion message. |
| `Data_Marker_D2D` | Output | 1 | The current D2D processed message has data phases. |
| `D2D_Resend_Req` | Input | 1 | Asserted by the Priority Encoder to indicate that it cannot receive messages from the Decoder currently due to being busy handling message from the Controller. |
| `UIRB_WR_EN` | Output | 1 | *(Defined in Table 3-33)* |
| `UIRB_RD_EN` | Output | 1 | *(Defined in Table 3-33)* |
| `UIRB_Addr` | Output | 24 | *(Defined in Table 3-33)* |
| `UIRB_Done` | Input | 1 | *(Defined in Table 3-33)* |
| `UIRB_Resp` | Input | 64 | *(Defined in Table 3-33)* |
| `state` | Input | 2 | *(Defined in Table 3-35)* |
| `Progress_stop` | Input | 1 | *(Defined in Table 3-35)* |

**Notes:**
* The `Mess_Info` bus simplifies D2D message handling by conveying key characteristics of the messages such as whether it is a RAR, a request/response, or a completion message without requiring header processing. Most importantly, it also indicates whether the message includes data phases.
* The `Sel` bus serves as the select signal for the de-multiplexer driven by the Decoder, which directs messages either to the UIRB, the D2D path, or for serialization over the SB link.

**Clocking & CDC:**
* **Clocking:** The block operates within the D2D (`LCLK`) clock domain.
* **CDC:** The block deals with signals from the Controller, UIRB and some other blocks of the Side Band Transmitter in the same domain so no CDC is introduced!

**Special Features & Optimization:**
* **State-Based Classification by Message Handling Behavior and Data Presence**
  * **Approach one: Combinational Decoder with Large Case Statement**
    This method uses a flat combinational structure (e.g., a large case or if-else block) to process each message type independently.
    *Why is it less suitable:*
    * It doesn't handle multi-cycle operations well (e.g., fetching data from a FIFO in a second cycle).
    * It becomes large and hard to maintain as the number of message types grows.
    * It lacks the ability to track temporal dependencies (e.g., wait for a response or a data fetch).
  * **Approach two:** In this design, the keyword is **Type-Abstraction** where the Decoder is implemented as a finite state machine (FSM), a deliberate choice driven by the observation that message handling depends primarily on the State, message destination (local vs. remote) and whether a data payload is present—not on the message type itself. This allows the design to consolidate similar handling patterns into shared states, reducing complexity. Each group of functionally similar messages is assigned two states: one for messages without data, and a follow-up state for those with data. This ensures proper sequencing and maintains alignment between headers and payloads, preventing protocol violations.

> **[IMAGE DESCRIPTION: Figure 3-13: SBTX Decoder FSM States]**
> State diagram starting at `IDLE`:
> * **Left Branch (`State == RESET / SBINIT`):** `IDLE` $\rightarrow$ `UR_Header` $\rightarrow$ `UR_Data` $\rightarrow$ returns to `IDLE`.
> * **Right Branch (`State == ACTIVE`):** `IDLE` $\rightarrow$ `D2D_Header`, which splits into:
>   * **Local:**
>     * *With Data:* `D2D_data` $\rightarrow$ `Wait Resp & send comp` $\rightarrow$ `IDLE`.
>     * *Without Data:* `Wait Resp & send comp` $\rightarrow$ `IDLE`.
>   * **Remote:**
>     * *With Data:* `D2D_data` $\rightarrow$ `Async. FIFO Write` $\rightarrow$ `IDLE`.
>     * *Without Data:* `Async. FIFO Write` $\rightarrow$ `IDLE`.

---

###### 3.3.1.2. D2D Data Integrity

**Block Functionality:**
The `D2D_Data_Integrity` module is responsible for receiving messages from the D2D interface via the RDI, verifying their integrity by checking both control and data parity errors, and once validated, storing the complete message in the Sync FIFO with the two header phases grouped together and, if present, the two data phases grouped together, for subsequent processing by the Decoder.

This module also serves as a central point for generating critical information bits by analyzing the message header. These include:
* **`Data_Marker`:** Indicates that the message contains a data payload. It propagates through various blocks in the SBTX, such as:
  * The Decoder, which uses it to fetch the corresponding data phases.
  * The Priority Encoder, where it triggers the priority lock mechanism.
  * The Transmit FSM, which withholds the `ser_done` signal until both the header and data phases have been fully serialized.
* **`Comp_Marker`:** Identifies completion messages and is used by the credit system to prevent issuing credits for such messages, as specified by the protocol.
* **`Req/Resp_Marker`:** Marks request/response-type messages, enabling the Sync FIFO to handle them in a specialized manner.

**Block Architecture:**

> **[IMAGE DESCRIPTION: Figure 3-14: SBTX D2D_Data_Integrity Architecture]**
> Block diagram of `D2D_Data_Integrity` receiving `lp_cfg[31:0]` and `lp_cfg_vld` on the left, and outputting `Message_Info[4:0]`, `Wr_En`, `UIE`, and `Interface_Mess[63:0]` on the top.

**Block Signals, Parameters & Configurability:**

**Table 3-38: SBTX D2D_Data_Integrity Parameters**

| Parameter | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |
| `INFO_WIDTH` | 5 |

**Table 3-39: SBTX D2D_Data_Integrity Interface**

| Signal | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `Interface_Mess` | Output | `DATA_WIDTH` | 2 phases of the D2D messages that could be Header or Data. |
| `WR_EN` | Output | 1 | Used to trigger a writing operation in the Sync. FIFO. |
| `UIE` | Output | 1 | When asserted, the module just received a parity-errored message from the D2D on the RDI Interface. |
| `Mess_Info` | Output | `INFO_WIDTH` | Group of bits that convey the key characteristics of the message. |
| `lp_cfg_vld` | Input | 1 | *(Defined in Table 3-32)* |
| `lp_cfg` | Input | 32 | *(Defined in Table 3-32)* |

**Notes:**
* The `Mess_Info` bus includes one additional bit compared to the Decoder's `Mess_Info` bus in Table 3-37. This extra bit indicates whether the message is a Request/Response type, a property utilized exclusively by the Sync FIFO.

**Clocking & CDC:**
* **Clocking:** The block operates within the D2D (`LCLK`) clock domain.
* **CDC:** The block deals with signals from the RDI interface so no CDC is introduced!

**Special Features & Optimization:**
* **Consecutive Messages on RDI Interface Handling:**
  *(Specification excerpt from Figure 3-15: "asserted independently for each phase. They must be asserted on consecutive clock cycles for transferring consecutive phases of the same packet. They may or may not assert on consecutive clock cycles when transferring phases of different packets. For packets with data, 64b of data is always transmitted over RDI or FDI; for 32b of valid payload, the most-significant 32b (Phase 4) of the packet are assigned to 0b before transfer.")*

To correctly handle writing the previous message into the FIFO after verifying parity errors, while also managing messages arriving in consecutive cycles, the module must operate in a pipelined manner that overlaps validation and storage stages without compromising data integrity.

> **[IMAGE DESCRIPTION: Figure 3-16: Consecutive D2D messages on RDI Interface Handling]**
> Timing diagram showing `clk`, `lp_cfg_vld`, `lp_cfg` (`Header ph1 M1`, `Header ph2 M1`, `Data ph1 M1`, `Data ph2 M1`, followed immediately on the next cycle by `Header ph1 M2`), `data_mess`, `fifo_wr_en`, `pack_reg_0`, and `fifo_data`:
> * During cycle 5 when `Header ph1 M2` arrives on `lp_cfg`, `pack_reg_0` captures `Header ph1 M2` while simultaneously `fifo_wr_en` asserts and `fifo_data` writes `{Header ph1 M1, Header ph2 M1}` into the Sync FIFO without losing data or stalling.

---

###### 3.3.1.3. Credits Handler

**Block Functionality:**
The `Credits_Handler` module represents the credit return logic of the SBTX and is responsible for maintaining the integrity of the credit system. It manages credit returns for various scenarios:

1. **Local RAR Completion:**
   When a local Register Access Request (RAR) is fully processed and the corresponding completion message is formed, the `comp_vld` signal is asserted. This signal is used to trigger a credit return, indicating that the resource consumed by the RAR is now free.
2. **Remote Message Handling via Async. FIFO:**
   Credits are also returned for remote messages once they are read from the Async. FIFO. Three key synchronized signals accompany each message:
   * **`Data_Marker`:** Ensures that a credit is returned only once per message, regardless of whether it carries data or not, since both consume the same credit.
   * **`Comp_Marker`:** Prevents credit return for completion messages, as per protocol, since completions do not consume credits.
   * **`D2D/PHY_Marker`:** Distinguishes between D2D messages and controller-originated messages. Only D2D messages are considered for credit return, as the controller messages do not participate in the credit system.

*(Specification excerpt from Figure 3-17: "to other sideband request credits (see Implementation Note below). The Adapter provisions for at least four remote register access requests from remote die Adapter. Each credit corresponds to 64b of header and 64b of data. Even requests that send no data or only send 32b of data consume one credit. Register Access completions do not consume a credit and must always sink.")*

**Special Cases – UR and UIE Messages:**
The module also handles credit return for Unsupported Requests (UR) and messages triggering Uncorrectable Internal Errors (UIE). These messages may occur during the Bring-Up phase or transitions such as `TRAINERROR` or `PHYRETRAIN`. Despite the system being in early or transitional states, credits must still be returned to maintain consistency, especially since D2D credit tracking is only updated upon exiting domain reset.

*(Specification excerpt from Figure 3-18 regarding `pl_cfg_crd`: "processed or deallocated from its internal buffers. See section 1.1.3.1 for additional flow control rules. A value of 1 sampled at a rising clock edge indicates a single credit return. Because the advertised credits are design parameters, the Adapter transmitter updates the credit counters with initial credits on domain reset exit, and no initialization credits are returned over the interface.")*

**Block Architecture:**

> **[IMAGE DESCRIPTION: Figure 3-19: SBTX Credit Handler Architecture]**
> Block diagram of `Credits_Handler` receiving `UR_Credit`, `Sel[1]`, `UIE` at the top, and `Comp_Marker`, `Data_Marker`, `D2D/PHY_Marker` on the right, outputting `pl_cfg_crd` at the bottom.

**Block Signals, Parameters & Configurability:**

**Table 3-40: SBTX Credit Handler Interface**

| Signal | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `UR_Credit` | Input | 1 | Asserted by the Decoder to notify the Credits system to release a credit. |
| `Sel` | Input | 1 | Asserted by the Decoder to notify the Credits system to release a credit. |
| `UIE` | Input | 1 | Asserted by the `D2D_Data_Integrity` module to notify the Credits system to release a credit. |
| `Comp_Marker` | Input | 1 | When asserted, this signal indicates that a completion message has exited the Asynchronous FIFO and is ready to be serialized onto the SB Link. |
| `Data_Marker` | Input | 1 | When asserted, this signal indicates that a Data message has exited the Asynchronous FIFO and is ready to be serialized onto the SB Link. |
| `D2D/PHY_Marker` | Input | 1 | When asserted, this signal indicates that a D2D message has exited the Asynchronous FIFO and is ready to be serialized onto the SB Link. |
| `pl_cfg_crd` *(Lp_cfg_crd)* | Output | 1 | *(Defined in Table 3-32)* |

**Clocking & CDC:**
* **Clocking:** The block operates within the D2D (`LCLK`) clock domain.
* **CDC:** The block deals with signals (`Data_Marker`, `Comp_Marker`, `D2D/PHY_Marker`) from the output of the Async. FIFO (Read domain), so these signals need to be synchronized to `LCLK`. Since they are all pulse signals, a Toggle Synchronizer is suitable for this case.

**Special Features & Optimization:**
* **Buffered Credit Return Mechanism for Concurrent Event Handling in D2D Credits System:**
  In this system, credit return signals serve as acknowledgments to the D2D layer, indicating that resources are available for new transactions. A credit is returned as a one-cycle, 1-bit pulse. These credit-triggering events originate from multiple functional blocks—such as the Async. FIFO, Decoder, and `D2D_Data_Integrity`—all of which can operate in parallel. Consequently, multiple credit return conditions may occur in the same clock cycle.
  However, the credit return interface supports only a single-bit pulse per cycle, making it incapable of handling multiple simultaneous credit acknowledgments directly. To resolve this, a **credit counter** is implemented to buffer outstanding credit returns. This counter ensures that:
  * All valid credit returns are eventually issued, preserving compliance with the D2D credit protocol.
  * Surplus credit returns (exceeding the one-per-cycle limit) are queued and sequentially released in subsequent cycles.

> **[IMAGE DESCRIPTION: Figure 3-20: SBTX Buffered Credits Return Mechanism]**
> Timing diagram showing `clk`, `local_RAR`, `UIE`, `D2D_PHY_Marker`, `Data_Marker`, `Comp_Marker`, and `pl_cfg_crd`:
> * In cycle 2, both `UIE` and `D2D_PHY_Marker` assert simultaneously (2 credits to return).
> * In cycle 3, `local_RAR` asserts (1 more credit to return, totaling 3 credits).
> * Consequently, `pl_cfg_crd` stays asserted continuously for 3 consecutive clock cycles (cycles 3, 4, and 5) to drain all 3 queued credit returns one per cycle.

---

###### 3.3.1.4. Sync. FIFO

**Block Functionality:**
The Sync. FIFO is mainly used to save messages from the RDI Interface (D2D Layer Messages).
1. **Depth Tailored for Worst-Case Throughput:**
   The FIFO is designed with a depth of 64 to accommodate up to 32 D2D messages, considering that each message can span two entries (header and optional data). This depth accounts for the worst-case scenario where all incoming messages are header-only and supports potential accumulation due to the limited throughput of the decoder—particularly during consecutive Local RAR requests, which may take multiple cycles to process individually.
2. **Priority-Based Read Mechanism Using Pointer Manipulation:**
   To ensure that higher-priority Req/Resp messages are not blocked by earlier but lower-priority Local RARs, the FIFO implements a priority mechanism. This allows it to output Req/Resp messages ahead of RARs, even if they were written later. This is achieved through enhanced pointer control, enabling selective access to entries based on message type while maintaining FIFO consistency.

**Block Architecture:**

> **[IMAGE DESCRIPTION: Figure 3-21: SBTX Sync FIFO Architecture]**
> Block diagram of `Sync. FIFO` with bottom inputs `Message_Info_in[4:0]`, `UIE`, `Interface_Mess[63:0]`, right inputs `RD_EN`, `WR_EN`, and right outputs `FIFO_Out[63:0]`, `Empty-Flag`, `Message_Info_out[3:0]`, `rd_ack`.

**Block Signals, Parameters & Configurability:**

**Table 3-41: SBTX Sync. FIFO Parameters**

| Parameter | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |
| `INFO_WIDTH` | 5 |

**Table 3-42: SBTX Sync. FIFO Interface**

| Signal | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `RD_EN` & `WR_EN` | Input | 1 | Write & Read enable of the FIFO generated by the `D2D_Data_Integrity` and `Decoder` modules respectively. |
| `Empty_Flag` | Output | 1 | Notify the Decoder when there are no more D2D messages to be processed. |
| `FIFO_Out` | Output | `DATA_WIDTH` | D2D Message from the FIFO. |
| `Mess_Info_Out` | Output | `INFO_WIDTH` *(4)* | Group of bits that convey the key characteristics of the message. |
| `UIE` | Input | 1 | When asserted, FIFO should not save the message on its data port. |
| `Mess_Info_In` | Input | `INFO_WIDTH+1` *(5)* | Group of bits that convey the key characteristics of the message with additional bit representing whether the Message is Req/Resp or not. |
| `Interface_Mess` | Input | `DATA_WIDTH` | D2D message to be saved in the FIFO. |

**Clocking & CDC:**
* **Clocking:** The block operates within the D2D (`LCLK`) clock domain.
* **CDC:** The block deals with signals from the Decoder & `D2D_Data_Integrity` Modules so no CDC is introduced!

---

###### 3.3.1.5. Priority Encoder

**Block Functionality:**
The Priority Encoder serves as an arbiter between the Decoder and Controller, coordinating access to Async. FIFO. Its design is optimized for low-contention scenarios with rare simultaneous message requests, leveraging a lightweight mechanism that ensures message integrity without added buffering overhead.

1. **Priority Lock Mechanism for Synchronized Dual-Source Arbitration:**
   The Priority Encoder acts as an arbiter between two sources—the Decoder and the Controller—both of which may request access to write messages into the Async. FIFO. To handle potential contention and ensure data integrity, it implements a **Priority Lock mechanism**. When either source requests access and asserts its `Data_Marker`, the arbiter grants exclusive access and locks priority to that source. It then ignores any further requests from the other source until the current source finishes writing both the header and associated data into the FIFO. This ensures atomicity of multi-phase message writes and prevents interleaving of partial messages from different sources.
2. **Resend-Based Flow Control Avoiding Data Buffering:**
   Instead of buffering or packing incoming messages from both sources, the arbiter employs a **Resend protocol**. If a source attempts to write while another has locked the priority, it is simply not acknowledged; the source is expected to retry transmission after the Resend signal is de-asserted. This design choice is justified by the low message arrival rate from both sources: Controller messages are sparse, typically separated by ~120 LCLK cycles, and Decoder activity primarily begins after Controller modules (e.g., PHY and Partner) complete training. The only rare overlap case involves error messages from the RDI module during active operation. Given the infrequency of such contention, this Resend strategy avoids unnecessary complexity and resource usage (e.g., packing registers) in the arbiter.

> **[IMAGE DESCRIPTION: Figure 3-22: SBTX Priority Encoder Resend Mechanism]**
> Timing diagram showing `clk`, `D2D_En`, `D2D_Data_Marker`, `D2D_Data`, `PHY_Resend_Req`, `PHY_En`, `PHY_Data_Marker`, and `PHY_Data`:
> * `D2D_En` and `D2D_Data_Marker` assert, locking the Priority Encoder for a 2-phase D2D message (`D2D Msg HP` followed by `D2D Msg DP`).
> * While `D2D Msg DP` is being written, `PHY_En` asserts to send `PHY Msg HP`. Because the Priority Encoder is locked, it asserts `PHY_Resend_Req` high.
> * Once `D2D Msg DP` finishes, `PHY_Resend_Req` deasserts, and `PHY Msg HP` is accepted.

**Block Architecture:**

> **[IMAGE DESCRIPTION: Figure 3-23: SBTX Priority Encoder "Arbiter" Architecture]**
> Block diagram of `Priority Encoder` with top outputs `D2D_Resend_Req`, `PHY_Resend_Req`, left inputs `Encoder_Mess[63:0]`, `D2D_Mess[63:0]`, `D2D_Data_Marker`, `Encoder_Data_Marker`, `D2D_Comp_Marker`, bottom inputs `Encoder_Mess_Vld`, `D2D_En`, and right outputs `FIFO_Data[63:0]`, `FIFO_WR_EN`, `Comp_Marker`, `Data_Marker`, `D2D/PHY_Marker`.

**Block Signals, Parameters & Configurability:**

**Table 3-43: SBTX Priority Encoder Parameters**

| Parameter | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |

**Table 3-44: SBTX Priority Encoder Interface**

| Signal | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `D2D_En` | Input | 1 | When asserted the Decoder is requesting to write a message in the Async. FIFO. |
| `D2D_Data_Marker` | Input | 1 | The message on `D2D_Data` has a Data phase. |
| `D2D_Comp_Marker` | Input | 1 | The message on `D2D_Data` is a completion message. |
| `D2D_Data` | Input | `DATA_WIDTH` | Remote D2D message. |
| `D2D_Resend_Req` | Output | 1 | Asserted to indicate that the module cannot handle the Decoder message due to being busy with handling a message from the Controller. |
| `FIFO_WR_En` | Output | 1 | FIFO Write Enable. |
| `FIFO_Data` | Output | `DATA_WIDTH` | D2D or Controller Message out of the FIFO *(to be written into the FIFO)*. |
| `Comp_Marker` | Output | 1 | When asserted, this signal indicates that a completion message has exited *(is entering)* the Asynchronous FIFO and is ready to be serialized onto the SB Link. |
| `Data_Marker` | Output | 1 | When asserted, this signal indicates that a Data message has exited *(is entering)* the Asynchronous FIFO and is ready to be serialized onto the SB Link. |
| `D2D/PHY_Marker` | Output | 1 | When asserted, this signal indicates that a D2D message has exited *(is entering)* the Asynchronous FIFO and is ready to be serialized onto the SB Link. |
| `Encoder_Mess_Vld` | Input | 1 | *(Defined in Table 3-35)* |
| `Encoder_Mess` | Input | 64 | *(Defined in Table 3-35)* |
| `Encoder_Data_Marker` | Input | 1 | *(Defined in Table 3-35)* |
| `PHY_Resend_Req` | Output | 1 | *(Defined in Table 3-34)* |

**Clocking & CDC:**
* **Clocking:** The block operates within the D2D (`LCLK`) clock domain.
* **CDC:** The block deals with signals from the Decoder & Controller Modules so no CDC is introduced!

---

###### 3.3.1.6. Tx FSM

**Block Functionality:**
The TX FSM is the first block operating in the SB Clock (`SB_CLK`) domain, responsible for driving data onto the `SBTX_DATA` lane. Its primary role is to control the transmission of either:
* Phases of valid messages.
* Training pattern (e.g., SBINIT pattern) during link initialization.

**FSM Behavior and States:**
* **During SBINIT:**
  * The FSM alternates between sending a predefined pattern for 1 ms and staying idle for 1 ms.
  * This sequence repeats 8 times, aiming to ensure consistent pattern detection on the SBRX lane.
  * Once the pattern is detected, the FSM sends 4 additional patterns to account for any timing skew between the two UCIe modules exiting reset.
  * It then transmits an `SBINIT_out_of_Reset` SB message until it's also detected.
* **In Active or Other States:**
  * The FSM monitors the Async FIFO for new messages.
  * If a message is present, it begins serializing its content onto the `SBTX_DATA` lane.

The FSM also generates an important signal required for UCIe functionality, as it monitors the `Data_Marker` of the message currently being serialized and asserts a `ser_done` signal only after the entire message—both header and data phases—has been fully serialized. This `ser_done` signal is then ANDed with the Empty flag of the Async FIFO to indicate that the FIFO is completely empty and the last message has been fully processed. This combined condition allows the system to safely transition to the RESET state, if required, ensuring that no message is left partially serialized and that protocol integrity is preserved during link shutdown or state changes.

**FSM States:**
The FSM uses a minimal state set to manage its functionality:
1. `IDLE` – Waiting for activity.
2. `Pattern_Operational` – Sending training pattern.
3. `Pattern_Off` – Holding line idle between pattern bursts.
4. `Pattern_Detected` – Sending post-detection patterns.
5. `Serialize` – Serializing message phases from FIFO & `"SBINIT_out_of_Reset"` SB Message.

**Why Mealy FSM?**
This FSM is implemented as a Mealy Machine because:
* It must respond immediately to input signals like Timers Alarms, `pattern_detected` and `fifo_empty`.
* It enables and coordinates modules based on real-time input conditions, ensuring correct timing and handshake behavior.
* Outputs (like enable signals) depend on both the current state and external inputs, aligning naturally with Mealy FSM semantics.

*(Specification excerpt from Figure 3-24: "4. If the UCIe Module successfully detects the pattern, it stops sending data and clock on its sideband Transmitters after four more iterations of pattern in Step 1. This will allow for any time differences in both UCIe Modules coming out of RESET. The UCIe Module sideband Transmitter and Receiver must now be enabled to send and receive sideband messages, respectively.")*

*(Specification excerpt from Figure 3-25: "The exit from TRAINERROR to RESET is implementation specific. For cases when there is no error escalation (i.e., RDI is not in LinkError), it is recommended to exit TRAINERROR as soon as possible. For cases when there is error escalation (i.e., RDI is in LinkError), it is required for Physical Layer to be in TRAINERROR as long as RDI is in LinkError. To avoid problems with entering RESET while transmitting sideband packets, any in-progress sideband packets must finish transmission before entering RESET state.")*

**Block Architecture:**

> **[IMAGE DESCRIPTION: Figure 3-26: SBTX TX FSM Architecture]**
> Block diagram of `TX_FSM` with top inputs `OPCODE[1:0]`, `Send_Pattern`, `Pattern_Received`, left inputs `Empty_Flag`, `Data_Marker`, left output `FIFO_RD`, right outputs `Patt_Gen_En`, `Ser_En`, `Out_Reset`, `Pattern_Cycle_Done`, `Ser_Done`, and bottom ports `Alarm_1ms` (in), `pattern_alarm` (in), `Start_1ms` (out), `alarm_64` (in), `alarm_32` (in).

**Block Signals, Parameters & Configurability:**

**Table 3-45: SBTX TX-FSM Parameters**

| Parameter | Width |
| :--- | :--- |
| `OPCODE_LENGTH` | 2 |

**Table 3-46: SBTX TX-FSM Interface (sheet 1 of 2)**

| Signal | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `Patt_Gen_En` | Output | 1 | Enable signal to activate the pattern generator. |
| `Ser_En` | Output | 1 | Enable signal to activate the Serializer. |
| `FIFO_RD` | Output | 1 | Enable signal to read Messages from the Async. FIFO to be serialized. |
| `Out_Reset` | Output | 1 | Signal to load the `SBINIT_out_of_Reset` message into the Serializer. |
| `Start_1ms` | Output | 1 | Enable signal to initiate the 1 ms timer that controls the alternation between transmitting and pausing the pattern. |
| `Alarm_32` | Input | 1 | Fire flag of the 32 cycles alarm. |
| `Alarm_64` | Input | 1 | Fire flag of the 64 cycles alarm. |

**Table 3-47: SBTX TX-FSM Interface (sheet 2 of 2)**

| Signal | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `Patt_alarm` | Input | 1 | The Fire flag is used to halt pattern transmission even if the 1 ms operation is still ongoing. |
| `Alarm_1ms` | Input | 1 | Fire flag of the 1 ms alarm. |
| `Empty_Flag` | Input | 1 | Async. FIFO Empty Flag. |
| `Data_Marker` | Input | 1 | Used to indicate that the output message from the Async. FIFO has Data phase. |
| `Patt_Received` | Input | 1 | *(Defined in Table 3-34)* |
| `Send_Pattern` | Input | 1 | *(Defined in Table 3-35)* |
| `OPCODE` (`State`) | Input | 2 | *(Defined in Table 3-35)* |
| `Patt_Cycle_Done` | Output | 1 | *(Defined in Table 3-34)* |
| `Ser_Done` | Output | 1 | *(Defined in Table 3-34)* |

**Clocking & CDC:**
* **Clocking:** The block operates within the SB clock domain.
* **CDC:** The block deals with signals from the LCLK Domain: `OPCODE` (bus) and `Send_Pattern` (signal).
  * For the Bus, since it reflects states of an FSM, a **Gray Synchronizer** is suitable for this case.
  * For the Signal, since the nature of the signal is a Level signal, a **2FF Synchronizer** (known as Level Synchronizer) is suitable.

> **[IMAGE DESCRIPTION: Figure 3-27: SBTX Signal controlling initialization Process Behavior]**
> Waveform diagram illustrating SBINIT initialization handshaking across `SBTX_Data`, `send_pattern`, `pattern_detected`, and `sb_o_detected`:
> * While `send_pattern` is high, `SBTX_Data` transmits `pattern` bursts.
> * When `pattern_detected` asserts high, `SBTX_Data` sends 4 final `pattern` bursts and then transitions to transmitting `SB_OUT_RESET` packets repeatedly until `sb_o_detected` asserts high and `send_pattern` deasserts low.

---

###### 3.3.1.7. SB CLK & Data Lanes Handler

**Block Functionality:**
The SB CLK & Data Lanes Handler is a composite module responsible for driving the `SBTX_DATA` and `SBTX_CLK` lanes. It consists of several sub-modules—namely, the Serializer, Strobe Generator, and Pattern Generator—all of which are orchestrated by enable signals issued by the TX FSM. The Serializer operates as a simple shift register used for message serialization. The Strobe Generator functions as a clock gating unit that controls the emission of `SBTX_CLK`. The Pattern Generator, implemented as a toggle register, outputs the alternating pattern `1010...` required for training sequences, typically repeated for 64 cycles. Additionally, two timers are employed to manage timing behavior during training phases, as Performant Mode Operation (PMO) is not supported in this implementation.

> **[IMAGE DESCRIPTION: Figure 3-28: SBTX Non PMO Operation]**
> Timing diagram showing non-PMO packet spacing on the sideband interface:
> * `Encapsulated MTP Header` (64 UI) $\rightarrow$ `IDLE` (32 UI) $\rightarrow$ ... $\rightarrow$ `Encapsulated MTP Payload` (64 UI) $\rightarrow$ `IDLE` (32 UI) $\rightarrow$ `Encapsulated MTP Header` (64 UI).
> * Annotates: *"1 Encapsulated MTP with maximum payload length of 7 QWORDs sent over 768 UI"* and *"A 'Link Management' packet can be sent here by arbiter, if pending, or another Encapsulated MTP can start here"*.

**Block Architecture:**

> **[IMAGE DESCRIPTION: Figure 3-29: SBTX SB CLK & Data Lane handler Architecture]**
> Internal block schematic of `SB CLK & Data Lanes Handler`:
> * `Patt_Gen_En` and `Ser_En` are ORed to drive `CLK_En` into `CLK_Generator`, producing `SBTX_CLK`.
> * `Patt_Gen_En` enables `Pattern_Generator`, producing `Pattern`.
> * `FIFO_RD` and `Out_Reset` are ORed to drive `Load` into `Serializer`.
> * A `Mux` controlled by `Out_Reset` selects between `FIFO_Data[63:0]` and `SBINIT_Out_of_Reset` as `Loaded_Data` for `Serializer`, producing `Serialized_Data`.
> * A `Mux` controlled by `Patt_Gen_En` selects between `Pattern` and `Serialized_Data` to output `SBTX_DATA`.
> * Both `Pattern_Generator` and `Serializer` feed an OR gate into `start_64` of `Timer_64`; `alarm_64` triggers `start_32` of `Timer_32`, generating `alarm_64` and `alarm_32` outputs.

**Block Signals, Parameters & Configurability:**

**Table 3-48: SBTX SB CLK Data lanes Handler Parameters**

| Parameter | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |

**Table 3-49: SBTX SB CLK Data lanes Handler Interface**

| Signal | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `Patt_Gen_En` | Input | 1 | Enable signal to activate the pattern generator. |
| `Ser_En` | Input | 1 | Enable signal to activate the Serializer. |
| `CLK_En` | Input | 1 | Enable signal to activate the Strobe Generator which is the ORing between the `Patt_Gen_En` & `Ser_En`. |
| `FIFO_Data` | Input | `DATA_WIDTH` | Message out of Async. FIFO. |
| `Load` | Input | 1 | The Serializer loading signal which is the ORing between the `FIFO_RD` & `Out_Reset` signals. |
| `Out_Reset` | Input | 1 | When asserted, the Serializer should keep loading the `"SBINIT_out_of_Reset"` message and serialize it. |
| `Alarm_32` | Output | 1 | Fire flag of the 32 cycles alarm. |
| `Alarm_64` | Output | 1 | Fire flag of the 64 cycles alarm. |
| `SBTX_CLK` | Output | 1 | *(Defined in Table 3-32)* |
| `SBTX_DATA` | Output | 1 | *(Defined in Table 3-32)* |

**Notes:**
* The `CLK_En` signal is the ORing between the `Patt_Gen_En` & `Ser_En` signals because the Strobe is accompanied with both Data and Pattern sent on the SB Lane.
* The `Load` signal of the Serializer is the ORing between the `FIFO_RD` & `Out_Reset` signals because the Serializer either serializes the Message read from the Async. FIFO or the `"SBINIT_out_of_Reset"` SB Message.

**Clocking & CDC:**
* **Clocking:** The block operates within the SB clock domain.
* **CDC:** The block deals with TX FSM signals so no CDC is introduced!

**Special Features & Optimization:**
* **Multiplexed Timer and Clock Resource Architecture for Unified Control of Training Pattern and Data Transmission in Non-PMO Mode Systems:**
  The system operates in two primary modes: training mode, where a repeating pattern is transmitted, and active mode, where actual messages are sent. In both modes, transmission occurs in bursts of 64 cycles of valid data, followed by 32 cycles of idle (low) signal. This fixed timing pattern compensates for the lack of Performant Mode Operation (PMO) and helps clearly define valid data windows.
  To manage this timing, the design employs two timers: one for the 64-cycle active phase and another for the 32-cycle idle phase. A shared clock generator produces a strobe signal used to gate data transmission in both modes. Since only one type of data (either pattern or message) is sent at a time, a multiplexer allows the pattern generator and serializer to share the same timers and strobe logic. This approach reduces hardware overhead while maintaining synchronized and deterministic timing behavior.

---

###### 3.3.1.8. Asynchronous FIFO

* **Pointers Gray Encoding:**
  Gray encoding is used in asynchronous FIFOs to safely transfer pointer values between different clock domains. Unlike binary counters, gray code changes only one bit at a time, reducing the risk of metastability during synchronization. This ensures that pointers are accurately interpreted when crossing domains, preventing false full or empty conditions. By using gray code, FIFO design becomes more robust and avoids data corruption. Overall, it enables reliable operation in systems with unsynchronized clocks.
* **FIFO Size:**
  The Asynchronous FIFO in this system is designed to buffer messages coming from two main sources: the Controller and the Decoder (RDI Module). Although both sources share the FIFO, they operate in different system states, which simplifies the depth analysis.
  1. **Controller Message Scenario – During Training State:**
     In the training phase, the following three controller modules may each generate a message:
     * **PHY Module:** typically initiates training-related control messages.
     * **Module Partner:** may respond to training requests.
     * **RDI Module:** handles error reporting or specific initialization steps.
     These messages are not concurrent due to the natural spacing in training operations. However, a worst-case snapshot can include:
     * A request initiated by one module.
     * A response triggered by the partner.
     * An error or state message generated by the RDI module.
     * **Worst-case total during training: 3 messages.**
  2. **Decoder (RDI) Scenario – During Active State:**
     In the active operating state, only remote messages are written into the FIFO. These include:
     * **REQ/RESP Messages or Advertising Capabilities:** Regular messages exchanged as part of UCIe protocol communication. These are handshake-based; each request waits for a response before sending the next. This limits the number of simultaneous messages naturally.
     * **Register Access Requests (RARs):** Sent from the D2D to access remote registers via a mailbox mechanism.
     *Important limitations and conditions:*
     * The RAR mechanism allows for up to 4 outstanding transactions because the system provisions 4 credits for remote access.
     * However, there's only one mailbox register, meaning that only one RAR can be active at any given time.
     * The additional credits were originally designed to support debug-related RARs, which would arise due to register access timeouts. But since debug RARs are not implemented, those cases are not considered.
     * **Worst-case total during active state: 5 remote messages** (1 RAR + 1 Completion + 1 REQ/RESP messages + 2 Advertise Capability).

**FIFO Depth Calculation:**
* Training phase max $= 3$ controller messages
* Active phase max $= 5$ remote messages
To accommodate this and support Gray-coded address synchronization (commonly used in async FIFOs to ensure safe pointer transitions between clock domains), the FIFO depth is rounded up to the nearest power of 2:
* **Minimum FIFO depth required: 8 entries**

---

#### 3.3.2. Sideband Receiver "SB_RX"

The `SB_RX` (Sideband Receiver) is a critical component in the physical layer design that handles the reception and processing of sideband communication packets.

The `SB_RX` module is responsible for:
* Receiving serial sideband data from the UCIe link.
* Converting it to parallel format.
* Validating and decoding the packets.
* Routing the processed data to appropriate system components and to the higher layer.
* Managing clock domain crossings between sideband and link clock domains.

These functionalities have been achieved using the following Sideband Receiver top module architecture as shown in Figure 3-30:

> **[IMAGE DESCRIPTION: Figure 3-30: Sideband Receiver Top Architecture]**
> Block diagram of `SB_RX` spanning SB_CLK (pink) and LCLK (blue) domains:
> * `RXCKSB` and `RXDATASB` enter `Deserializer`, whose parallel output goes through a 1x2 Demux controlled by `path_sel` (via `Synchronizer`) either to `Pattern Detector` (outputs `pattern_detected` directly, and `pattern_detected_sync` / `sb_o_detected_sync` via `Synchronizer`) or to `Async FIFO`.
> * `Decoder` (in LCLK domain) reads from `Async FIFO`, receives `completion_sel`, outputs `module_en`, `module_partner_en`, `rdi_en`, `decoder_error`, `controller_data_in[64:0]`, and routes packets to `Completion Buffer` (which also accepts `tx_completion_data_in[64:0]`), `Sync FIFO`, and `Request Buffer`.
> * `priority Register` arbitrates between `Completion Buffer`, `Sync FIFO`, and `Request Buffer` using credit counts from `Counter` (incremented by `lp_cfg_crd`) and handshake flags (`lp_clk_ack`, `active_flag`), outputting `clk_hs_start`, `pl_cfg[31:0]`, and `pl_cfg_vld`.

Sideband Receiver has an interface with Controller, UCIe Link, RDI Interface, Sideband Transmitter, and LTSM as shown in Figure 3-31:

> **[IMAGE DESCRIPTION: Figure 3-31: Sideband Receiver Interface]**
> Pinout block diagram of `SB_RX` with `lclk`, `sys_rst`, `sb_clk`, `sb_sys_rst` at the top:
> * **Left (`Controller`):** `path_sel` (in), `clk_hs_start` (out), `pattern_detected_sync` (out), `sb_o_detected_sync` (out), `module_en` (out), `module_partner_en` (out), `rdi_en` (out), `decoder_error` (out), `controller_data_in[64:0]` (out).
> * **Right:**
>   * `UCIE Link`: `RXCKSB` (in), `RXDATASB` (in).
>   * `SB_TX`: `completion_sel` (in), `tx_comp_data_in[64:0]` (in), `pattern_detected` (out).
>   * `LTSM`: `active_flag` (in).
>   * `RDI Interface`: `lp_cfg_crd` (in), `pl_cfg_vld` (out), `pl_cfg[31:0]` (out), `lp_clk_ack` (in).

All parameters and signals of the `SB_RX` (Sideband Receiver) top module are fully described in Tables 3-50, 3-51, and 3-52:

**Table 3-50: Sideband Receiver Parameters**

| Parameters | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |
| `CHUNK_WIDTH` | 32 |
| `FIFO_DEPTH` | 2, 8, 64 |
| `DESTINATION_SEL` | 2 |

**Table 3-51: Sideband Receiver Signals Description (sheet 1 of 2)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `lclk` | Input | 1 | **From Interface:** Link clock signal. |
| `sb_clk` | Input | 1 | **From Interface:** Sideband clock signal. |
| `sys_rst` | Input | 1 | **From Interface:** Active-low asynchronous link reset signal. |
| `sb_sys_rst` | Input | 1 | **From Interface:** Active-low asynchronous sideband reset signal. |
| `RXCKSB` | Input | 1 | **From UCIE Link:** UCIe Link Clock signal associated with serial data. |
| `RXDATASB` | Input | 1 | **From UCIE Link:** Serial data input received bit-by-bit. |
| `completion_sel` | Input | 1 | **From SB TX:** This signal indicates that we receive a completion packet from `SB_TX`, so the decoder should register its data until `SB_TX` completes. |
| `tx_completion_data_in` | Input | `DATA_WIDTH+1` | **From SB TX:** Completion packet originating from the `SB_TX` module. This packet represents a response to a register access request initiated by the local die. |
| `active_flag` | Input | 1 | **From LTSM:** This signal indicates that the system is in active state, meaning the clock is ungated and logic operations can proceed. |
| `lp_cfg_crd` | Input | 1 | **From RDI Interface:** This signal indicates that the Adapter has space available in its buffer to receive packets. When this signal is asserted, it means increment credit counter. |

**Table 3-52: Sideband Receiver Signals Description (sheet 2 of 2)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `lp_clk_ack` | Input | 1 | **From RDI Interface:** Signal indicates the successful completion of the clock handshake process intended to remove clock gating. |
| `path_sel` | Input | 1 | **From Controller:** Control signal used to demultiplex the output data from the Deserializer module; the data is routed either to the Pattern Detector block or the Asynchronous FIFO for further processing or storage. |
| `controller_data_in` | Output | `DATA_WIDTH+1` | **To Controller:** Decoded and validated data input from the Decoder module to the Controller. |
| `clk_hs_start` | Output | 1 | **To Controller:** This signal is asserted to initiate the clock handshake with the adapter layer, requesting transition to normal clock mode. |
| `module_en` | Output | 1 | **To Controller:** Enable signal that activates `phy_module` based on the decoded message type. |
| `module_partner_en` | Output | 1 | **To Controller:** Enable signal that activates `phy_module_partner` based on the decoded message type. |
| `rdi_en` | Output | 1 | **To Controller:** Enable signal that activates `rdi_module` based on the decoded message type. |
| `decoder_error` | Output | 1 | **To Controller:** A flag set when a parity error, message format error, or unrecognized message type is detected, indicating invalid data. |
| `sb_o_detected_sync` | Output | 1 | **To Controller:** Synchronized flag to `lclk` asserted on detection of `out_of_reset` packet. |
| `pattern_detected_sync` | Output | 1 | **To Controller:** Synchronized flag to `lclk` asserted on detection of the fixed pattern twice. |
| `pattern_detected` | Output | 1 | **To SB Tx:** Flag asserted on detection of the fixed pattern twice. |
| `pl_cfg` | Output | `CHUNK_WIDTH` | **To RDI Interface:** Half of the selected 64-bit packet. |
| `pl_cfg_vld` | Output | 1 | **To RDI Interface:** Signal is high when `pl_cfg` holds valid data. |

Figure 3-32 shows the detailed architecture of Sideband Receiver.

> **[IMAGE DESCRIPTION: Figure 3-32: Sideband Receiver Detailed Architecture]**
> Detailed signal-level schematic of `SB_RX`:
> * **Right (`sb_clk` domain, pink):** `Deserializer` captures `RXDATASB` on `RXCKSB` and outputs `deser_data_out[63:0]` and `data_valid` to a 1x2 `Demux` controlled by `path_sel_sync` (from `Synchronizer` driven by `path_sel`). Branch 1 goes to `Pattern_detector` (`pattern_detected` and `sb_p_detected` pass through two `Synchronizer` blocks to `lclk` domain). Branch 0 writes `async_fifo_data_in[63:0]` into `Async_fifo` using `async_fifo_wr_en`.
> * **Middle (`lclk` domain, blue):** `Decoder` reads `async_fifo_data_out[63:0]` via `decoder_rd_en`, checks `completion_sel`, asserts `decoder_error`, `rdi_en`, `module_en`, `module_partner_en`, and sends `decoder_data_out[64:0]` to a 1x4 `Demux` controlled by `dest_sel[1:0]`.
>   * Output `controller_data_in[64:0]` goes to Controller.
>   * Output `request_data_in[64:0]` writes into `Request packet_buffer`.
>   * Output `sync_fifo_data_in[64:0]` writes into `Sync_fifo`.
>   * Output `completion_data_in[64:0]` passes through a `Mux` (selected by `completion_sel` to also allow `tx_completion_data_in[64:0]`) into `Completion packet_buffer`.
> * **Left (`lclk` domain, blue):** `Priority Register block` reads from `Completion packet_buffer`, `Sync_fifo`, and `Request packet_buffer` based on `credits[4:0]` from `Up_Down_Counter` (decremented by `credit_decr`, incremented by `lp_cfg_crd`), `active_flag`, and `lp_clk_ack`, generating `clk_hs_start`, `pl_cfg[31:0]`, and `pl_cfg_vld`.

##### Sideband Receiver Submodules Description

###### 3.3.2.1. Deserializer

The Deserializer module functions as a serial-to-parallel converter that transforms incoming serial data into a parallel data word of configurable width (64 bits). It is specifically designed where the serial data stream is received using a dedicated clock signal (`RXCKSB`) that operates at the same nominal frequency as the system clock (`sb_clk`) but originates from an independent clock source. Although the frequencies are matched, the differing sources result in asynchronous behavior due to potential phase misalignment or jitter.

This module performs three primary functions:
* It captures incoming serial bits on the falling edge of the `RXCKSB` signal.
* It accumulates the received bits and assembles them into a complete parallel word of width defined by the parameter `DATA_WIDTH`.
* Once a full word is collected, it safely transfers the output into the system clock domain (`sb_clk`) by using proper clock domain crossing techniques to ensure data integrity and prevent metastability.

Figure 3-33 shows the block diagram of Deserializer:

> **[IMAGE DESCRIPTION: Figure 3-33: Deserializer Diagram]**
> Block diagram of `Deserializer` with `sb_clk` and `sb_sys_rst` at top, `RXCKSB` and `RXDATASB` inputs on the right, and `deser_data_out[63:0]` and `data_valid` outputs on the left.

All parameters and signals of the Deserializer submodule are fully described in Tables 3-53 and 3-54:

**Table 3-53: Deserializer Parameters**

| Parameters | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |

**Table 3-54: Deserializer Signals Description**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `sb_clk` | Input | 1 | **From Interface:** System clock used for output and control; same frequency as `RXCKSB`, but different clock source. |
| `sb_sys_rst` | Input | 1 | **From Interface:** Active-low asynchronous reset signal. |
| `RXCKSB` | Input | 1 | **From UCIE Link:** Clock signal associated with serial data; sampling occurs on the negative edge. |
| `RXDATASB` | Input | 1 | **From UCIE Link:** Serial data input received bit-by-bit. |
| `deser_data_out` | Output | `DATA_WIDTH` | **To 1x2 Demux:** Parallel output of width `DATA_WIDTH`; updated when a full word is assembled. |
| `data_valid` | Output | 1 | **To Pattern Detector and Asynchronous FIFO:** Asserted for one cycle of `sb_clk` when `deser_data_out` is valid. |

---

###### 3.3.2.2. Pattern Detector

The Pattern Detector module monitors the `pattern_data_in` bus of width `DATA_WIDTH` (64 bits), and asserts two output signals `pattern_detected` and `sb_o_detected` when defined conditions are met, based on LTSM state:
* **`pattern_detected`:**
  Detects a fixed 64-bit pattern (`0x5555555555555555`) on two consecutive valid inputs. The output is asserted only on the second occurrence.
  * This detection logic is enabled only during the `RESET` and `SBINIT` states.
* **`sb_o_detected`:**
  Identifies the correct reception of an `SBINIT` out-of-reset packet.
  * This detection is active only in the `SBINIT` state.

Figure 3-34 shows the block diagram of Pattern Detector:

> **[IMAGE DESCRIPTION: Figure 3-34: Pattern Detector Diagram]**
> Block diagram of `Pattern Detector` with `sb_clk` and `sb_sys_rst` at top, `Pattern_data_in[63:0]` and `data_valid` inputs on the right, and `pattern_detected` and `sb_o_detected` outputs on the left.

All parameters and signals of the Pattern Detector submodule are fully described in Tables 3-55 and 3-56:

**Table 3-55: Pattern Detector Parameters**

| Parameters | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |

**Table 3-56: Pattern Detector Signals Description**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `sb_clk` | Input | 1 | **From Interface:** System clock driving the detection logic. |
| `sb_sys_rst` | Input | 1 | **From Interface:** Active-low asynchronous reset signal. |
| `pattern_data_in` | Input | `DATA_WIDTH` | **From 1x2 Demux:** Parallel input data bus for pattern detection (width configurable). |
| `data_valid` | Input | 1 | **From Deserializer:** Enable signal indicating when `pattern_data_in` is valid. |
| `pattern_detected` | Output | 1 | **To Synchronizer and SB_Tx:** Flag asserted on detection of the fixed pattern twice. |
| `sb_o_detected` | Output | 1 | **To Synchronizer:** Flag asserted on detection of `SBINIT_out_of_reset` packet. |

---

###### 3.3.2.3. Asynchronous FIFO

The Asynchronous FIFO module is a dual-clock FIFO designed to safely transfer 64-bit data across two asynchronous clock domains: the Sideband clock domain (`sb_clk`) for writing and the Link clock domain (`lclk`) for reading.

The FIFO has a depth of one entry, where:
* The entry stores valid sideband packet data, which is written once every 96 cycles of the sideband clock. This interval is based on the fact that 64 bits are received serially and accumulated via a deserializer, with each Unit Interval (UI) spanning 32 sideband clock cycles *(64-bit packet + 32-cycle low gap = 96 cycles)*.
* The write operation is enabled only after the correct detection of the `SBINIT` out-of-reset packet. Once enabled, the FIFO remains active for the subsequent Link Training and Status Machine (LTSM) states starting from `SBINIT`, allowing reliable data transfer during sideband protocol handshaking and link bring-up stages.

Figure 3-35 shows the block diagram of Asynchronous FIFO:

> **[IMAGE DESCRIPTION: Figure 3-35: Asynchronous FIFO Diagram]**
> Dual-domain block diagram of `Async FIFO` with `sys_rst` and `lclk` on the left (blue) and `sb_clk` and `sb_sys_rst` on the right (pink). Right inputs: `async_fifo_wr_en`, `async_fifo_data_in[63:0]`. Left ports: `async_fifo_rd_en` (in), `async_fifo_data_out[63:0]` (out), `async_fifo_empty` (out).

All parameters and signals of the Asynchronous FIFO submodule are fully described in Tables 3-57 and 3-58:

**Table 3-57: Asynchronous FIFO Parameters**

| Parameters | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |

**Table 3-58: Asynchronous FIFO Signals Description**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `lclk` | Input | 1 | **From Interface:** Read domain clock. |
| `sb_clk` | Input | 1 | **From Interface:** Write domain clock. |
| `sys_rst` | Input | 1 | **From Interface:** Active-low asynchronous reset for the read domain. |
| `sb_sys_rst` | Input | 1 | **From Interface:** Active-low asynchronous reset for the write domain. |
| `async_fifo_data_in` | Input | `DATA_WIDTH` | **From 1x2 Demux:** 64-bit write data input. |
| `async_fifo_wr_en` | Input | 1 | **From Deserializer:** Write enable signal. |
| `async_fifo_rd_en` | Input | 1 | **From Decoder:** Read enable signal. |
| `async_fifo_data_out` | Output | `DATA_WIDTH` | **To Decoder:** 64-bit data output. |
| `async_fifo_empty` | Output | 1 | **To Decoder:** High when FIFO is empty (prevents reading). |

---

###### 3.3.2.4. Decoder

The Decoder Module serves as a critical interface that interprets incoming 64-bit data packets and directs them to appropriate system components based on message type and content. Its primary function is to analyze the raw input data, verify its integrity, decode the message type, and generate control signals that enable or disable specific modules accordingly.

The module tasks are:
1. **Message Parsing and Identification:**
   The module inspects the incoming 64-bit message, focusing particularly on bits `[21:14]`, which encode the message type. This type field determines how the rest of the message should be interpreted, whether as a data packet, a control packet, a memory read/write command, or other specialized message formats.
2. **Header and Data Integrity Verification:**
   To ensure reliable operation, the decoder performs a parity check on each header by comparing a dedicated parity bit (bit 62) with the XOR of the remaining bits `[61:0]`.
   For messages with data, which typically consist of a header packet followed by one data packet, the decoder saves the parity flag from the header packet (`dp_reg`). This saved parity is then used to verify the parity of the subsequent data packet. This mechanism provides an additional layer of data integrity verification across message segments, ensuring that data packets are validated consistently with their headers.
3. **Control Signal Generation:**
   Depending on the decoded message type and the parity check results (including header-data parity verification), the decoder asserts or de-asserts several enable signals (`module_en`, `module_partner_en`, `rdi_en`) that activate different modules. This selective enabling ensures that only the relevant functional blocks process the current message.
4. **Message Sequencing and State Management:**
   Many messages span multiple data words, beginning with a header followed by payload. The decoder maintains internal state flags (`header_flag`, `waiting_for_data`, `data_flag`, `ignore_flag`) to track its progress through these messages. After receiving a header with no errors, the decoder sets flags indicating it is awaiting subsequent data packets and uses the saved data parity flag to verify the integrity of these packets. This state management prevents data misinterpretation and helps synchronize decoding across clock cycles.
5. **Destination Selection and Routing:**
   The decoder uses the message content to set destination select signals (`dest_sel`), guiding the data to the appropriate units for processing. This routing ensures efficient data flow within the system and proper handling of diverse message types.
6. **Error Handling and Safety:**
   When an error is detected (such as parity failure or unrecognized message type), the decoder flags the error via `decoder_error` and disables all enable signals. This prevents corrupted or invalid data from propagating and potentially causing system malfunction.
7. **Header Data Packet Indicator:**
   The decoder's output includes an additional bit that signals whether the current header is followed by a data packet. This distinction is crucial for the credit-based flow control system, where each credit corresponds to a complete message consisting of both the header and its associated data packet. By indicating the presence of a data packet, the decoder helps the credit system decrement credits correctly (once per full message), preventing double decrementing when both header and data arrive separately. This ensures accurate tracking of available credits, avoids resource mismanagement, and maintains efficient data flow and buffer utilization within the system.

Figure 3-36 shows the block diagram of Decoder:

> **[IMAGE DESCRIPTION: Figure 3-36: Decoder Diagram]**
> Block diagram of `Decoder` with `lclk` and `sys_rst` at top, `async_fifo_empty`, `decoder_data_in[63:0]`, and `completion_sel` inputs on the right, `decoder_data_out[64:0]` *(labeled `decoder_data_in[64:0]` in diagram)* and `decoder_rd_en` outputs on the left, and `dest_sel[1:0]`, `module_en`, `module_partner_en`, `rdi_en`, and `decoder_error` outputs at the bottom.

All parameters and signals of the Decoder submodule are fully described in Tables 3-59, 3-60, and 3-61:

**Table 3-59: Decoder Parameters**

| Parameters | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |
| `DESTINATION_SEL` | 2 |

**Table 3-60: Decoder Signals Description (sheet 1 of 2)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `lclk` | Input | 1 | **From Interface:** System clock signal. |
| `sys_rst` | Input | 1 | **From Interface:** Active-low asynchronous reset signal. |
| `decoder_data_in` | Input | `DATA_WIDTH` | **From Asynchronous FIFO:** The 64-bit input data bus carrying incoming message packets. Each packet may represent a header, or data payload. |
| `async_fifo_empty` | Input | 1 | **From Asynchronous FIFO:** This signal indicates that valid data is present in *(or absent from)* the FIFO and available for reading. |
| `completion_sel` | Input | 1 | **From SB_Tx:** This signal indicates that we receive a completion packet from `sb_tx`, so the decoder should register its data until `sb_tx` completes. |

**Table 3-61: Decoder Signals Description (sheet 2 of 2)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `decoder_data_out` | Output | `DATA_WIDTH+1` | **To 1x4 Demux:** Decoded and validated data output. Includes an additional status bit indicating whether the decoder is waiting for the remaining data of the current header packet. |
| `decoder_rd_en` | Output | 1 | **To Asynchronous FIFO:** Control signal that enables reading packets from the asynchronous FIFO into the decoder module. |
| `dest_sel` | Output | `DESTINATION_SEL` | **To 1x4 Demux:** A bus of signals selecting the destination block within the system for the current message data. |
| `module_en` | Output | 1 | **To Controller:** Enable signal that activates `phy_module` based on the decoded message type. |
| `module_partner_en` | Output | 1 | **To Controller:** Enable signal that activates `phy_module_partner` based on the decoded message type. |
| `rdi_en` | Output | 1 | **To Controller:** Enable signal that activates `rdi_module` based on the decoded message type. |
| `decoder_error` | Output | 1 | **To Controller:** A flag set when a parity error, message format error, or unrecognized message type is detected, indicating invalid data. |

---

###### 3.3.2.5. Synchronous FIFO

The Synchronous FIFO module implements a parameterizable synchronous First-In-First-Out (FIFO) buffer, tailored for use in a sideband receiver datapath. It enables reliable, orderly, and synchronized storage of incoming packets based on the system clock, ensuring no data loss or corruption occurs during packet handoff between processing blocks.

This FIFO supports standard operations such as write and read through `wr_en` and `rd_en` signals, respectively, while asserting `full` and `empty` flags to prevent overflow or underflow conditions. The `wr_data` and `rd_data` ports are both `(DATA_WIDTH+1)` bits wide, where the extra bit is used to encode metadata—specifically, whether the current packet is a standalone header or a header followed by an associated data packet. This additional information is essential for ensuring protocol compliance and supporting a robust credit-based flow control mechanism.

This module is instantiated three times in the design to serve different traffic types with varying requirements in terms of priority and buffer depth:
1. **Completion Packet FIFO (Highest Priority):**
   * **Purpose:** Stores completion packets received from the opposite die in response to local register access or from the local die.
   * **Depth:** 8 entries as the system supports up to 4 outstanding register access requests. Each completion can include both a header and a data packet (worst case), leading to a maximum of 8 packets.
   * **Priority:** This FIFO has the highest reading priority in the system without credit consumption.
2. **Request Packet FIFO (Lowest Priority):**
   * **Purpose:** Buffers register access request packets that are to be processed locally received from the remote die.
   * **Depth:** 2 entries as only 1 outstanding register access request is allowed from the opposite die. Since each request may contain a header and optional data, 2 entries are sufficient.
   * **Priority:** This FIFO has the lowest read priority, as these requests are less time-critical than completion or general-purpose messages.
3. **General Message FIFO:**
   * **Purpose:** Handles all other packet types, including memory, control, and sideband messages.
   * **Depth:** 64 entries as the system supports 32 credits for such messages, and since each message may consist of a header and a data packet, 64 entries are needed to buffer worst-case traffic.
   * **Priority:** Medium priority, read only when higher-priority FIFOs (completion) are empty.

Figure 3-37 shows the block diagram of Synchronous FIFO:

> **[IMAGE DESCRIPTION: Figure 3-37: Synchronous FIFO Diagram]**
> Block diagram of `Sync FIFO` with `lclk` and `sys_rst` at top, `wr_en`, `wr_data[64:0]`, and `rd_en` inputs on the right, and `full`, `rd_data[64:0]`, and `empty` outputs on the left.

All parameters and signals of the Synchronous FIFO submodule are fully described in Tables 3-62, 3-63, and 3-64:

**Table 3-62: Synchronous FIFO Parameters**

| Parameters | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |
| `FIFO_DEPTH` | 2, 8, 64 |

**Table 3-63: Synchronous FIFO Signals Description (sheet 1 of 2)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `lclk` | Input | 1 | **From Interface:** System clock signal. |
| `sys_rst` | Input | 1 | **From Interface:** Active-low asynchronous reset. |
| `wr_data` | Input | `DATA_WIDTH+1` | **From 1x4 Demux:** Input data to be written into FIFO. Extended by 1 bit for packet-type tagging. |

**Table 3-64: Synchronous FIFO Signals Description (sheet 2 of 2)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `wr_en` | Input | 1 | **From Decoder:** Write enable. When high and FIFO is not full, `wr_data` is stored into FIFO. |
| `rd_en` | Input | 1 | **From Priority Register:** Read enable. When high and FIFO is not empty, `rd_data` is updated. |
| `rd_data` | Output | `DATA_WIDTH+1` | **To Priority Register:** Output data read from FIFO. |
| `empty` | Output | 1 | **To Priority Register:** FIFO empty flag. Asserted when no data is available for reading. |

---

###### 3.3.2.6. Priority Register

The Priority Register module is responsible for managing prioritized data output from three FIFO buffers within the sideband receive path. It implements intelligent arbitration and sequencing logic to select one of three potential data sources, chunk the 64-bit packet into two 32-bit halves, and output valid register data.

This module:
1. Selects one valid data source (from the three FIFOs: sync, completion, or request) based on priority and credit availability.
2. Manages read enable signals to pull data safely from the selected FIFO.
3. Chunks 64-bit data into 32-bit halves, outputting one half at a time using `reg_out` (`pl_cfg`), while storing the other half temporarily.
4. Asserts a data-valid flag and optionally a credit-decrement signal if the message is not a register access completion.
5. Ensures that no data is sent while clock gating is active, by enforcing a handshake protocol before transmission. Data output is only initiated once the clock gating is removed, either by completing the clock handshake with the adapter layer or entering the active state, guaranteeing that data is transferred only when the link is ready and power gating is properly handled.

Figure 3-38 shows the block diagram of Priority Register:

> **[IMAGE DESCRIPTION: Figure 3-38: Priority Register Diagram]**
> Block diagram of `Priority Register`:
> * **Top:** `lclk` (in), `clk_hs_start` (out), `sys_rst` (in).
> * **Right Inputs:** `completion_pkt_data[64:0]`, `completion_pkt_empty`, `sync_fifo_data[64:0]`, `sync_fifo_empty`, `request_pkt_data[64:0]`, `request_pkt_empty`.
> * **Bottom Inputs:** `lp_clk_ack`, `avail_credit`, `active_flag`.
> * **Left Outputs:** `completion_rd_en`, `sync_rd_en`, `request_rd_en`, `credit_decr`, `pl_cfg[31:0]`, `pl_cfg_vld`.

All parameters and signals of the Priority Register submodule are fully described in Tables 3-65, 3-66, and 3-67:

**Table 3-65: Priority Register Parameters**

| Parameters | Width |
| :--- | :--- |
| `DATA_WIDTH` | 64 |
| `CHUNK_WIDTH` | 32 |

**Table 3-66: Priority Register Signals Description (sheet 1 of 2)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `lclk` | Input | 1 | **From Interface:** System clock signal. |
| `sys_rst` | Input | 1 | **From Interface:** Active-low asynchronous reset signal. |
| `completion_pkt_data` | Input | `DATA_WIDTH+1` | **From Completion Buffer Packet:** Data from `Completion_packet_buffer`. Bit `[64]` is a flag for credit decrement; bits `[63:0]` carry the actual packet. |
| `sync_fifo_data` | Input | `DATA_WIDTH+1` | **From Synchronous FIFO:** Data from `Sync_fifo`. Bit `[64]` is a flag for credit decrement. Bits `[63:0]` carry the actual packet. |
| `request_pkt_data` | Input | `DATA_WIDTH+1` | **From Request Buffer Packet:** Data from `Request_packet_buffer`. Bit `[64]` is a flag for credit decrement. Bits `[63:0]` carry the actual packet. |
| `completion_pkt_empty` | Input | 1 | **From Completion Buffer Packet:** This signal indicates if Completion Packet Buffer is empty. Used to gate reading. |
| `sync_fifo_empty` | Input | 1 | **From Synchronous FIFO:** This signal indicates if the Sync FIFO is empty. Used to gate reading. |
| `request_pkt_empty` | Input | 1 | **From Request Buffer Packet:** This signal indicates if Request Packet Buffer is empty. Used to gate reading. |
| `active_flag` | Input | 1 | **From LTSM:** This signal indicates that the system is in the active state, meaning the clock is ungated and logic operations can proceed. |
| `avail_credit` | Input | 1 | **From Credit Counter:** This signal indicates if credits are available (for Sync and Request FIFOs). Required before initiating a read. |

**Table 3-67: Priority Register Signals Description (sheet 2 of 2)**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `lp_clk_ack` | Input | 1 | **From RDI Interface:** This signal indicates the successful completion of the clock handshake process intended to remove clock gating and resume normal operation. |
| `pl_cfg` | Output | `CHUNK_WIDTH` | **To RDI Interface:** Half of the selected 64-bit packet. |
| `pl_cfg_vld` | Output | 1 | **To RDI Interface:** This signal is high when `pl_cfg` holds valid data. |
| `completion_rd_en` | Output | 1 | **To Completion Buffer Packet:** Read enable for `Completion_packet_buffer`. |
| `sync_rd_en` | Output | 1 | **To Synchronous FIFO:** Read enable for `Sync_fifo`. |
| `request_rd_en` | Output | 1 | **To Request Buffer Packet:** Read enable for `Request_packet_buffer`. |
| `credit_decr` | Output | 1 | **To Credit Counter:** This signal indicates that credit should be decremented. Only asserted if the 65th bit (`[64]`) of the selected packet is 1. |
| `clk_hs_start` | Output | 1 | **To Controller:** This signal is asserted to initiate the clock handshake with the adapter layer, requesting transition to normal clock mode. |

---

###### 3.3.2.7. Counter

The Counter module implements a parameterizable up-down counter used to manage credit availability. The counter supports both increment (`up`) and decrement (`down`) operations but ensures that no change occurs when both signals are asserted simultaneously.

In this design, the counter:
* Starts fully loaded when reset is deasserted, representing full credit availability.
* Increments when `up` is high and `down` is low, unless already at maximum value.
* Decrements when `down` is high and `up` is low, unless already at zero.
* Holds when both `up` and `down` are either high or low.

Figure 3-39 shows the block diagram of Counter:

> **[IMAGE DESCRIPTION: Figure 3-39: Counter Diagram]**
> Block diagram of `Counter` with `lclk` and `sys_rst` at top, `up` and `down` inputs on the right, and `count[4:0]` output on the left.

All parameters and signals of the Counter submodule are fully described in Tables 3-68 and 3-69:

**Table 3-68: Counter Parameters**

| Parameters | Width |
| :--- | :--- |
| `WIDTH` | 5 |

**Table 3-69: Counter Signals Description**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `lclk` | Input | 1 | **From Interface:** System clock signal. |
| `sys_rst` | Input | 1 | **From Interface:** Active-low asynchronous reset; sets counter to its maximum value when asserted (represents all credits available). |
| `up` | Input | 1 | **From RDI Interface:** This signal requests to increment the counter by 1. |
| `down` | Input | 1 | **From Priority Register:** This signal requests to decrement the counter by 1. |
| `count` | Output | `WIDTH` | **To Priority Register:** The output bus represents the current number of available credits. |

---

###### 3.3.2.8. Synchronizer

In asynchronous systems where different modules operate under distinct clock domains, metastability becomes a significant risk. To ensure reliable communication between such domains, dedicated synchronization logic must be employed. The Synchronizer module is a fundamental two-stage flip-flop synchronizer designed to safely transfer a single-bit control signal from one clock domain to another.

This module is instantiated three times in the sideband receive system to handle signals that must cross from one clock domain to another. Specifically:
* **Inputs to Controller (`pattern_detected` and `sb_o_detected`):**
  Some input signals are originally generated in the `sb_clk` domain but are needed by the controller, which operates in the `lclk` domain. These signals are passed through instances of the Synchronizer to ensure reliable and stable handover between domains.
* **Outputs from the Controller (`path_sel`):**
  Conversely, the controller produces output signal that must be interpreted back in the `sb_clk` domain. This output is also synchronized using the same Synchronizer module when transitioning from `lclk` to `sb_clk`.

Figure 3-40 shows the block diagram of Synchronizer:

> **[IMAGE DESCRIPTION: Figure 3-40: Synchronizer Diagram]**
> Block diagram of `Synchronizer` with `clk_dst` and `rst_n` at top, input signal on the left, and synchronized output signal on the right.

All signals of the Synchronizer submodule are fully described in Table 3-70:

**Table 3-70: Synchronizer Signals Description**

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `clk_dst` | Input | 1 | **From Destination Domain:** Clock signal of the destination domain. |
| `rst_n` | Input | 1 | **From Destination Domain:** Active-low asynchronous reset signal. |
| `signal_src` | Input | 1 | **From Source Domain:** The asynchronous signal originating from the source domain. |
| `signal_dst` | Output | 1 | **To Destination Domain:** The synchronized output of the signal, safe for use in the destination clock domain. |