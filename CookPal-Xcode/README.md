# CookPal for iPad

A native SwiftUI project for iPadOS 17 or later. Open **CookPal.xcodeproj** in Xcode, select the **CookPal** scheme, choose your connected iPad, and press **Run**. In **Signing & Capabilities**, choose your Apple development team before running on a physical iPad. An iPad simulator is useful for checking the layout and typed navigation. Use an iPad to verify recording with its microphone.

## Speak to navigate

1. Tap **Speak to navigate**, then **Start listening**.
2. Allow microphone access. If you are using Apple Speech, allow speech recognition access when asked.
3. Say **“Show my groceries”**, **“Go home”**, or, with a recipe open, **“Next step”** or **“Read this step.”**
4. Tap **Use command**. The app also stops recording after 18 seconds.

Apple Speech is selected initially. It shows what it hears as you speak and uses on-device recognition when supported. To use ElevenLabs, tap **Voice settings**, enter an ElevenLabs API key with Speech to Text access, and tap **Save key**. The app selects ElevenLabs and saves the key in the iPad’s Keychain. No key is included in the project. When ElevenLabs is selected, the short recording is sent to ElevenLabs Scribe v2. CookPal deletes the temporary recording when the request completes or is cancelled. A typed command remains available.

## Prototype scope

Guided recipes, timers, grocery lists and routines use native controls. Grocery and routine changes are stored on the iPad. The app opens the Uber Eats grocery site when requested. Oven controls and phone and video call flows are simulations.
