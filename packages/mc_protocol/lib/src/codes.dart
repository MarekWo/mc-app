// Codes of firmware 1.19 (examples/companion_radio/MyMesh.cpp).

/// MAX_FRAME_SIZE of the firmware's serial interfaces.
const maxFrameSize = 176;

/// The longest packet the RX log reports: the frame has 3 bytes before it.
const maxLoggedPacket = maxFrameSize - 3;

/// The longest packet the radio takes to send as it is: the command has 2
/// bytes before it.
const maxRawPacket = maxFrameSize - 2;

/// The most the radio signs at once (MAX_SIGN_DATA_LEN).
const maxSignData = 8 * 1024;

/// Text the firmware can put into one packet (MAX_TEXT_LEN), in bytes.
/// In a channel the sender's name and ": " count too.
const maxTextBytes = 160;

/// The protocol version this app understands (DEVICE_QUERY). From 3 on,
/// queued messages carry the SNR.
const appProtocolVersion = 3;

/// The version of the protocol (firmware 1.18) with a console of the radio itself.
const consoleProtocol = 14;

abstract final class Cmd {
  static const appStart = 1;
  static const sendTxtMsg = 2;
  static const sendChannelTxtMsg = 3;
  static const getContacts = 4;
  static const getDeviceTime = 5;
  static const setDeviceTime = 6;
  static const sendSelfAdvert = 7;
  static const setAdvertName = 8;
  static const addUpdateContact = 9;
  static const syncNextMessage = 10;
  static const setRadioParams = 11;
  static const setTxPower = 12;
  static const resetPath = 13;
  static const setAdvertPosition = 14;
  static const removeContact = 15;
  static const shareContact = 16;
  static const importContact = 18;
  static const reboot = 19;
  static const getBattAndStorage = 20;
  static const exportPrivateKey = 23;
  static const importPrivateKey = 24;
  static const deviceQuery = 22;
  static const sendLogin = 26;
  static const logout = 29;
  static const getContactByKey = 30;
  static const getChannel = 31;
  static const setChannel = 32;
  static const signStart = 33;
  static const signData = 34;
  static const signFinish = 35;
  static const sendTracePath = 36;
  static const setDevicePin = 37;
  static const setOtherParams = 38;
  static const sendTelemetryReq = 39;
  static const sendBinaryReq = 50;
  static const factoryReset = 51;
  static const setFloodScope = 54;
  static const sendAnonReq = 57;
  static const sendControlData = 55;
  static const getStats = 56;
  static const setAutoAdd = 58;
  static const getAutoAdd = 59;
  static const setPathHashMode = 61;
  static const setDefaultFloodScope = 63;
  static const getDefaultFloodScope = 64;
  static const sendRawPacket = 65;

  /// A line for the radio's own console, from [consoleProtocol] on.
  static const runCli = 66;
}

abstract final class Resp {
  static const ok = 0;
  static const err = 1;
  static const contactsStart = 2;
  static const contact = 3;
  static const endOfContacts = 4;
  static const selfInfo = 5;
  static const sent = 6;
  static const contactMsg = 7;
  static const channelMsg = 8;
  static const currTime = 9;
  static const noMoreMessages = 10;
  static const battAndStorage = 12;
  static const deviceInfo = 13;
  static const privateKey = 14;

  /// This build does not give its key out, or take another.
  static const disabled = 15;
  static const contactMsgV3 = 16;
  static const channelMsgV3 = 17;
  static const channelInfo = 18;
  static const signStart = 19;
  static const signature = 20;
  static const stats = 24;
  static const autoAddConfig = 25;
  static const channelData = 27;
  static const defaultFloodScope = 28;
  static const cliReply = 29;
}

abstract final class Push {
  static const advert = 0x80;
  static const pathUpdated = 0x81;
  static const sendConfirmed = 0x82;
  static const msgWaiting = 0x83;
  static const loginSuccess = 0x85;
  static const loginFail = 0x86;
  static const logRx = 0x88;
  static const traceData = 0x89;
  static const newAdvert = 0x8A;
  static const telemetry = 0x8B;
  static const binaryResponse = 0x8C;
  static const controlData = 0x8E;
  static const contactDeleted = 0x8F;
  static const contactsFull = 0x90;

  /// The radio sends these by itself, at any time.
  static bool isPush(int code) => code >= 0x80;
}

/// Questions to another node (REQ_TYPE_...).
abstract final class ReqType {
  static const status = 0x01;
  static const telemetry = 0x03;

  /// The repeaters it hears directly, in pages.
  static const neighbours = 0x06;

  /// From firmware 1.12 of the node ([LoginReply.level] 2) on.
  static const ownerInfo = 0x07;
}

/// Questions a repeater answers without a login: only by a direct route, and
/// four in three minutes from everyone together.
abstract final class AnonType {
  static const regions = 0x01, owner = 0x02, clock = 0x03;
}

/// The upper half of the first byte of control data; the lower half of an
/// answer is the type of the node.
abstract final class ControlType {
  static const discoverRequest = 0x80;
  static const discoverResponse = 0x90;
}

abstract final class ErrCode {
  static const unsupportedCmd = 1;
  static const notFound = 2;
  static const tableFull = 3;
  static const badState = 4;
  static const fileIo = 5;
  static const illegalArg = 6;

  /// Not of the firmware: it said [Resp.disabled].
  static const disabled = -1;
}

/// Bits of the auto-add byte. The types count only while manual approval is on
/// (bit 0 of manual_add_contacts); while it is off every node is added.
abstract final class AutoAddBit {
  static const overwriteOldest = 0x01;
  static const chat = 0x02;
  static const repeater = 0x04;
  static const room = 0x08;
  static const sensor = 0x10;
  static const types = chat | repeater | room | sensor;
}

abstract final class TxtType {
  static const plain = 0;
  static const cliData = 1;

  /// A room post: four bytes of its author's key come before the text.
  static const signedPlain = 2;
  static const cliCommand = 3;
}
