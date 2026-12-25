// Codes of firmware 1.19 (examples/companion_radio/MyMesh.cpp).

/// MAX_FRAME_SIZE of the firmware's serial interfaces.
const maxFrameSize = 176;

/// Text the firmware can put into one packet (MAX_TEXT_LEN), in bytes.
/// In a channel the sender's name and ": " count too.
const maxTextBytes = 160;

/// The protocol version this app understands (DEVICE_QUERY). From 3 on,
/// queued messages carry the SNR.
const appProtocolVersion = 3;

abstract final class Cmd {
  static const appStart = 1;
  static const sendTxtMsg = 2;
  static const sendChannelTxtMsg = 3;
  static const getContacts = 4;
  static const getDeviceTime = 5;
  static const syncNextMessage = 10;
  static const getBattAndStorage = 20;
  static const deviceQuery = 22;
  static const getContactByKey = 30;
  static const getChannel = 31;
  static const setFloodScope = 54;
  static const getStats = 56;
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
  static const contactMsgV3 = 16;
  static const channelMsgV3 = 17;
  static const channelInfo = 18;
  static const stats = 24;
  static const channelData = 27;
}

abstract final class Push {
  static const advert = 0x80;
  static const pathUpdated = 0x81;
  static const sendConfirmed = 0x82;
  static const msgWaiting = 0x83;
  static const logRx = 0x88;
  static const newAdvert = 0x8A;
  static const contactDeleted = 0x8F;
  static const contactsFull = 0x90;

  /// The radio sends these by itself, at any time.
  static bool isPush(int code) => code >= 0x80;
}

abstract final class ErrCode {
  static const unsupportedCmd = 1;
  static const notFound = 2;
  static const tableFull = 3;
  static const badState = 4;
  static const fileIo = 5;
  static const illegalArg = 6;
}

abstract final class TxtType {
  static const plain = 0;
  static const cliData = 1;

  /// A room post: four bytes of its author's key come before the text.
  static const signedPlain = 2;
  static const cliCommand = 3;
}
