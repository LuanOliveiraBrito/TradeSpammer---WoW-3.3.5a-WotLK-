#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
TradeSpamNotifier.py
====================
Monitora a pasta Screenshots/ do WoW em tempo real.
Quando o addon TradeSpammer recebe um whisper, ele tira um Screenshot().
Este script detecta o novo arquivo e abre uma notificação do Windows.

Como usar:
    1. Instale o addon TradeSpammer no WoW
    2. No jogo, configure: /spam msg Vendo Nexus Crystal 2g PST
    3. Inicie o spam: /spam start
    4. Em outro terminal, rode: python TradeSpamNotifier.py
    5. Quando alguém te mandar whisper, você recebe uma notificação Windows!

Dependências:
    pip install winotify
    (ou: pip install win10toast - alternativa)
"""

import os
import sys
import time
import glob
import argparse
import ctypes
from datetime import datetime
from pathlib import Path

# ============================================================================
# Configuração
# ============================================================================

# Caminho da pasta do WoW (ajuste se necessário)
WOW_PATHS = [
    r"C:\Users\Luan\Downloads\World of Warcraft 3.3.5a",
    os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."),
]

# Intervalo de checagem (segundos)
CHECK_INTERVAL = 1.0

# ============================================================================
# Encontrar pasta do WoW
# ============================================================================

def find_wow_path():
    """Encontra o diretório raiz do WoW"""
    for path in WOW_PATHS:
        path = os.path.normpath(path)
        wow_exe = os.path.join(path, "Wow.exe")
        if os.path.isfile(wow_exe):
            return path
        # Talvez o exe tenha outro nome
        if os.path.isdir(os.path.join(path, "Interface")):
            return path
    return None


def get_screenshots_path(wow_path):
    """Retorna o caminho da pasta Screenshots/"""
    ss_path = os.path.join(wow_path, "Screenshots")
    return ss_path


# ============================================================================
# Notificação Windows
# ============================================================================

def notify_windows_messagebox(title, message):
    """
    Mostra uma MessageBox do Windows.
    Funciona em qualquer Windows sem dependências extras.
    """
    MB_OK = 0x00000000
    MB_ICONEXCLAMATION = 0x00000030
    MB_TOPMOST = 0x00040000
    MB_SETFOREGROUND = 0x00010000
    
    ctypes.windll.user32.MessageBoxW(
        0,
        message,
        title,
        MB_OK | MB_ICONEXCLAMATION | MB_TOPMOST | MB_SETFOREGROUND
    )


def notify_winotify(title, message):
    """
    Mostra uma toast notification do Windows 10/11.
    Requer: pip install winotify
    """
    try:
        from winotify import Notification, audio
        
        toast = Notification(
            app_id="WoW TradeSpammer",
            title=title,
            msg=message,
            duration="long",
        )
        toast.set_audio(audio.Default, loop=False)
        toast.show()
        return True
    except ImportError:
        return False


def notify_win10toast(title, message):
    """
    Alternativa: win10toast
    Requer: pip install win10toast
    """
    try:
        from win10toast import ToastNotifier
        
        toaster = ToastNotifier()
        toaster.show_toast(
            title,
            message,
            duration=10,
            threaded=True,
        )
        return True
    except ImportError:
        return False


def send_notification(title, message, use_messagebox=False):
    """Envia notificação usando o melhor método disponível"""
    if use_messagebox:
        notify_windows_messagebox(title, message)
        return
    
    # Tentar winotify primeiro
    if notify_winotify(title, message):
        return
    
    # Tentar win10toast
    if notify_win10toast(title, message):
        return
    
    # Fallback: MessageBox
    print("  (Usando MessageBox - instale 'winotify' para toast notifications)")
    notify_windows_messagebox(title, message)


# ============================================================================
# Beep sonoro
# ============================================================================

def play_beep():
    """Toca um beep alto no Windows"""
    import winsound
    # Tocar 3 beeps rápidos
    for _ in range(3):
        winsound.Beep(1000, 200)  # 1000Hz, 200ms
        time.sleep(0.1)


# ============================================================================
# Monitor de Screenshots
# ============================================================================

def get_screenshot_files(screenshots_path):
    """Retorna set de arquivos na pasta de screenshots"""
    if not os.path.isdir(screenshots_path):
        return set()
    
    files = set()
    for ext in ("*.tga", "*.jpg", "*.jpeg", "*.png", "*.bmp"):
        for f in glob.glob(os.path.join(screenshots_path, ext)):
            files.add(f)
    
    return files


def monitor_screenshots(wow_path, use_messagebox=False, play_sound=True):
    """
    Loop principal: monitora a pasta Screenshots/ para novos arquivos.
    Quando detecta um novo, dispara notificação.
    """
    screenshots_path = get_screenshots_path(wow_path)
    
    print(f"Monitorando: {screenshots_path}")
    print(f"Intervalo de checagem: {CHECK_INTERVAL}s")
    print(f"Som: {'ON' if play_sound else 'OFF'}")
    print(f"Notificação: {'MessageBox' if use_messagebox else 'Toast (com fallback para MessageBox)'}")
    print()
    print("Aguardando whispers... (Ctrl+C para parar)")
    print("-" * 50)
    
    # Capturar o estado atual (ignorar screenshots existentes)
    known_files = get_screenshot_files(screenshots_path)
    print(f"Screenshots existentes ignorados: {len(known_files)}")
    print()
    
    notification_count = 0
    
    try:
        while True:
            time.sleep(CHECK_INTERVAL)
            
            current_files = get_screenshot_files(screenshots_path)
            new_files = current_files - known_files
            
            if new_files:
                notification_count += 1
                
                for new_file in sorted(new_files):
                    filename = os.path.basename(new_file)
                    timestamp = datetime.now().strftime("%H:%M:%S")
                    
                    print(f"[{timestamp}] >>> WHISPER DETECTADO! Screenshot: {filename}")
                    
                    # Beep
                    if play_sound:
                        try:
                            play_beep()
                        except Exception:
                            pass
                    
                    # Notificação Windows
                    send_notification(
                        "🔔 WoW - Whisper Recebido!",
                        f"Alguem respondeu no WoW!\n\nScreenshot: {filename}\nHora: {timestamp}\n\nAbra o WoW para ver a mensagem.",
                        use_messagebox=use_messagebox,
                    )
                
                # Atualizar lista conhecida
                known_files = current_files
            
    except KeyboardInterrupt:
        print()
        print(f"Parado. Total de notificações: {notification_count}")


# ============================================================================
# Main
# ============================================================================

def main():
    parser = argparse.ArgumentParser(
        description="WoW TradeSpammer - Monitor de Whispers via Screenshots"
    )
    parser.add_argument(
        "--wow-path",
        type=str,
        default=None,
        help="Caminho para a pasta do WoW (ex: C:\\Games\\WoW)",
    )
    parser.add_argument(
        "--messagebox",
        action="store_true",
        help="Usar MessageBox ao invés de toast notification",
    )
    parser.add_argument(
        "--no-sound",
        action="store_true",
        help="Desativar beep sonoro",
    )
    parser.add_argument(
        "--interval",
        type=float,
        default=1.0,
        help="Intervalo de checagem em segundos (padrão: 1.0)",
    )
    args = parser.parse_args()
    
    global CHECK_INTERVAL
    CHECK_INTERVAL = args.interval
    
    print("=" * 50)
    print("  WoW TradeSpammer - Whisper Notifier")
    print("=" * 50)
    print()
    
    # Encontrar WoW
    wow_path = args.wow_path
    if not wow_path:
        wow_path = find_wow_path()
    
    if not wow_path:
        print("ERRO: Pasta do WoW nao encontrada!")
        print("Use: python TradeSpamNotifier.py --wow-path \"C:\\caminho\\WoW\"")
        sys.exit(1)
    
    print(f"WoW encontrado: {wow_path}")
    
    # Verificar/criar pasta Screenshots
    ss_path = get_screenshots_path(wow_path)
    if not os.path.isdir(ss_path):
        print(f"Pasta Screenshots nao existe. Criando: {ss_path}")
        os.makedirs(ss_path, exist_ok=True)
    
    # Verificar bibliotecas de notificação
    has_winotify = False
    has_win10toast = False
    try:
        import winotify
        has_winotify = True
        print("winotify: OK (toast notifications)")
    except ImportError:
        pass
    
    if not has_winotify:
        try:
            import win10toast
            has_win10toast = True
            print("win10toast: OK (toast notifications)")
        except ImportError:
            pass
    
    if not has_winotify and not has_win10toast:
        print("Nenhuma lib de toast encontrada. Usando MessageBox do Windows.")
        print("Para toast notifications, instale: pip install winotify")
        args.messagebox = True
    
    print()
    
    # Iniciar monitoramento
    monitor_screenshots(
        wow_path,
        use_messagebox=args.messagebox,
        play_sound=not args.no_sound,
    )


if __name__ == "__main__":
    main()
