# 鱼缸蓝牙连接功能需求文档

## Introduction

本文档定义鱼缸蓝牙连接功能的需求规范，允许用户通过 BLE 低功耗蓝牙连接水质检测设备，实时获取鱼缸的水温、pH、TDS 等数据，并在首页和详情页展示连接状态和实时数据。

## Glossary

- **BLE**：Bluetooth Low Energy，低功耗蓝牙技术
- **GATT**：Generic Attribute Profile，BLE 数据传输协议
- **Aquarium**：鱼缸，App 中管理的水族箱实体
- **BleDevice**：蓝牙设备，符合养鱼 BLE 协议的硬件设备
- **Service UUID**：BLE 服务标识符，本协议使用 0xFFF0
- **Characteristic**：BLE 特征值，用于数据读写

## Requirements

### Requirement 1

**User Story:** As a fish keeper, I want to bind a Bluetooth device to my aquarium, so that I can monitor water quality data automatically.

#### Acceptance Criteria

1. WHEN a user opens the aquarium edit page THEN the system SHALL display a "Bind Bluetooth Device" option
2. WHEN a user clicks "Bind Bluetooth Device" THEN the system SHALL start BLE scanning and display discovered devices with name prefix "Aqua"
3. WHEN a user selects a device from the scan list THEN the system SHALL attempt GATT connection and read device info from 0xFFF1
4. WHEN connection succeeds THEN the system SHALL save the device ID to the aquarium record and display binding success
5. WHEN a user wants to unbind THEN the system SHALL remove the device ID from aquarium and disconnect if connected

---

### Requirement 2

**User Story:** As a fish keeper, I want to see Bluetooth connection status on my aquarium card, so that I know which aquarium is currently connected.

#### Acceptance Criteria

1. WHEN an aquarium has a bound Bluetooth device AND the device is connected THEN the system SHALL display a Bluetooth icon on the aquarium card
2. WHEN an aquarium has a bound Bluetooth device AND the device is disconnected THEN the system SHALL display a grayed-out Bluetooth icon
3. WHEN an aquarium has no bound Bluetooth device THEN the system SHALL NOT display any Bluetooth icon
4. WHEN connection state changes THEN the system SHALL update the icon within 1 second

---

### Requirement 3

**User Story:** As a fish keeper, I want to receive real-time water quality data from my Bluetooth device, so that I can monitor my aquarium without manual input.

#### Acceptance Criteria

1. WHEN a Bluetooth device is connected THEN the system SHALL subscribe to Status Notify characteristic 0xFFF2
2. WHEN the device sends status data THEN the system SHALL parse temperature, pH, TDS, and water level values
3. WHEN parsed data is available THEN the system SHALL update the aquarium's current readings in real-time
4. WHEN the device reports alarm bits THEN the system SHALL display corresponding warning indicators

---

### Requirement 4

**User Story:** As a fish keeper, I want the app to manage single active connection, so that battery and stability are optimized.

#### Acceptance Criteria

1. WHEN a user connects to a new device AND another device is already connected THEN the system SHALL disconnect the previous device first
2. WHEN the app enters background THEN the system SHALL disconnect the active BLE connection
3. WHEN the app returns to foreground THEN the system SHALL NOT auto-reconnect without user action
4. WHEN a user manually taps an aquarium card with bound device THEN the system SHALL attempt to connect to that device

---

### Requirement 5

**User Story:** As a fish keeper, I want to see real-time data on the aquarium detail page, so that I can monitor water quality in detail.

#### Acceptance Criteria

1. WHEN viewing aquarium detail page with connected device THEN the system SHALL display live temperature reading from BLE
2. WHEN viewing aquarium detail page with connected device THEN the system SHALL display live pH reading from BLE
3. WHEN viewing aquarium detail page with connected device THEN the system SHALL display live TDS reading from BLE
4. WHEN BLE data updates THEN the system SHALL refresh the displayed values within 1 second
5. WHEN device is disconnected THEN the system SHALL display last known values with "offline" indicator

---

### Requirement 6

**User Story:** As a fish keeper, I want to control my aquarium devices via Bluetooth, so that I can manage lighting and feeding remotely.

#### Acceptance Criteria

1. WHEN a user toggles light control AND device is connected THEN the system SHALL send light command 0x10 to characteristic 0xFFF3
2. WHEN a user triggers manual feeding AND device is connected THEN the system SHALL send feed command 0x12 to characteristic 0xFFF3
3. WHEN a user adjusts temperature setting AND device is connected THEN the system SHALL send temperature command 0x11 to characteristic 0xFFF3
4. IF device is not connected THEN the system SHALL display "Please connect device first" message

---

### Requirement 7

**User Story:** As a developer, I want a centralized BLE manager, so that all Bluetooth operations are handled consistently.

#### Acceptance Criteria

1. THE BleManager SHALL provide methods for scanning, connecting, disconnecting, and data operations
2. THE BleManager SHALL maintain current connection state and expose it via observable property
3. THE BleManager SHALL parse incoming data according to the aquarium BLE protocol specification
4. THE BleManager SHALL handle errors gracefully and provide meaningful error messages
5. THE BleManager SHALL support device binding persistence through local storage

---

*Document created: 2025-12-21*
*Status: Draft*
