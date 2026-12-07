@{
    # ortak.ps1 - strings of the shared helper functions (English)
    # {0}, {1} ... : [string]::Format placeholders

    # Status badges (aligned to 7 characters in the console)
    'ortak.rozet.iyi'            = 'GOOD'
    'ortak.rozet.dikkat'         = 'CAUTION'
    'ortak.rozet.uyari'          = 'WARNING'
    'ortak.rozet.bilgi'          = 'INFO'
    'ortak.rozet.atlandi'        = 'SKIPPED'

    'ortak.win_eski'             = 'Windows (pre-10)'

    # Banner and step bar
    'ortak.banner_baslik'        = 'USED LAPTOP TEST TOOL'
    'ortak.banner_alt'           = 'Portable test kit  ·  Runs from a USB stick  ·  No installation'
    'ortak.adim'                 = ' STEP {0}/{1} '
    'ortak.tamamlanan'           = '  completed: {0}%'
    'ortak.yapilacaklar'         = 'To do'
    'ortak.bilinmeyen_hata'      = 'unknown error'

    # User input
    'ortak.eh_secenek'           = ' [Y/N]'
    'ortak.eh_atla'              = ' (S = skip) '
    'ortak.eh_tekrar'            = 'Please type Y, N or S and press Enter.'
    'ortak.bos_gecilebilir'      = ' (optional): '
    'ortak.sayi_anlasilamadi'    = 'Could not read the number, try again? (e.g. 3450)'
    'ortak.enter_hazir'          = 'Press Enter when ready...'
    'ortak.devam_enter'          = 'Press Enter to continue.'

    # Tool lookup / start
    'ortak.arac_tanimsiz'        = 'unknown tool: {0}'
    'ortak.arac_bulunamadi'      = 'tool not found: {0} (files missing or removed by security software)'
    'ortak.arac_mimari'          = '{0} does not run on this processor architecture ({1})'
    'ortak.arac_arm64'           = '{0} does not run on ARM64 devices (needs a hardware driver)'
    'ortak.arac_smodu'           = '{0} cannot run (Windows S mode does not allow .exe files)'
    'ortak.arac_yonetici'        = '{0} needs administrator rights'
    'ortak.adim_atlandi_ek'      = '; step skipped'
    'ortak.arac_dosya_yok'       = 'tool file not found: {0} (security software may have removed it)'
    'ortak.arac_smodu_baslat'    = 'tool could not start (Windows S mode does not allow .exe files)'
    'ortak.arac_uac'             = 'tool could not open: administrator permission was not given (UAC)'
    'ortak.arac_guvenlik'        = 'tool could not open (blocked by security software)'
    'ortak.arac_erisim'          = 'tool could not open: access denied (security software or permissions)'
    'ortak.arac_ilke'            = 'tool could not open (blocked by system policy / application control)'
    'ortak.arac_mimari_acilamadi' = 'tool could not open (does not run on this processor architecture)'
    'ortak.arac_acilamadi'       = 'tool could not open: {0}'
    'ortak.arac_kapandi'         = 'tool could not open (security software may have blocked it)'
    'ortak.cikis_kodu'           = ' [exit code {0}]'
    'ortak.arac_varsayilan'      = 'Tool'
    'ortak.arac_erken_kapandi'   = 'The {0} window closed shortly after starting (this can happen with some drivers or security software).'
    'ortak.arac_erken_not'       = 'This step will be skipped. Press Enter to continue.'
    'ortak.arac_kapandi_bilgi'   = 'The {0} window closed. If you closed it, that is fine.'
    'ortak.sayfa_bulunamadi'     = 'page not found: {0}'
    'ortak.sayfa_acilamadi'      = 'page could not open: {0}'
}
