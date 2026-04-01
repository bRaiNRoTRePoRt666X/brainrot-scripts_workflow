#!/usr/bin/env python3
"""
Brainrot environment loader — Python side of the empire.
Loads .env and exposes constants for every dept script.
"""
import os
from dotenv import load_dotenv

load_dotenv()

BRAINROT_API_KEY = os.getenv("BRAINROT_API_KEY")
VFX_SECRET = os.getenv("VFX_SECRET")
REPORT_TOKEN = os.getenv("REPORT_TOKEN")
BLENDER_PATH = os.getenv("BLENDER_PATH", "/usr/bin/blender")


def brainrot_banner():
    print("🧠 BRAINROT EMPIRE v666 — Environment loaded")
    print(f"API Key: {'✅ present' if BRAINROT_API_KEY else '❌ missing'}")


if __name__ == "__main__":
    brainrot_banner()
