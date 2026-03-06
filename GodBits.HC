#include "Adam/God.HC";

U0 ExportGodBits()
{
  OutU8(0x3F8+3, 0x80);
  OutU8(0x3F8+0, 1);
  OutU8(0x3F8+1, 0);
  OutU8(0x3F8+3, 3);
  OutU8(0x3F8+2, 0xC7);
  GodBits(64);
  while (TRUE) {
    if (InU8(0x3F8+5) & 0x20)
      OutU8(0x3F8, GodBits(8));
    Yield;
  }
}

Spawn(&ExportGodBits);
