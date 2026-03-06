// GodBitsDivine.HC — True divine entropy over COM1
// Each 8 bytes requires a GodBits(64) spacebar press.
// Run in foreground (needs keyboard focus for GodBits dialog).

U0 GodBitsDivineExport()
{
  // Configure COM1: 115200 baud, 8N1
  OutU8(0x3F8+3, 0x80);
  OutU8(0x3F8+0, 1);
  OutU8(0x3F8+1, 0);
  OutU8(0x3F8+3, 3);
  OutU8(0x3F8+2, 0xC7);

  I64 i;
  while (TRUE) {
    // Block until user presses spacebar — true divine entropy
    U64 bits = GodBits(64);
    U8 *p = &bits;
    for (i = 0; i < 8; i++) {
      while (!(InU8(0x3F8+5) & 0x20))
        Yield;
      OutU8(0x3F8, p[i]);
    }
  }
}

GodBitsDivineExport;
"GodBitsDivine: each 8 bytes = 1 spacebar press on COM1.\n";
