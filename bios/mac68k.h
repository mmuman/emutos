void mac68k_machine_detect(void);
const char *mac68k_machine_name(void);

void mac68k_screen_init(void);
/*WORD mac68k_check_moderez(WORD moderez);*/
void mac68k_get_current_mode_info(UWORD *planes, UWORD *hz_rez, UWORD *vt_rez);
/*void mac68k_setphys(const UBYTE *addr);*/
const UBYTE *mac68k_physbase(void);
