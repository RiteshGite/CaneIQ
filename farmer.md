# CaneIQ farmer guide

Use CaneIQ on an Android phone to check a sugarcane field, see the weather, scan a leaf or ask a question.

**First time here?** [Install CaneIQ](#1-install-caneiq) → [Save a field](#2-save-your-first-field) → [Check the field name and weather](#4-read-home-and-forecast). You can do all three without a Google Cloud account.

**Already using CaneIQ?** [Change or delete a field](#3-change-or-delete-a-field) · [Scan a leaf](#5-scan-a-leaf) · [Ask AI](#6-ask-ai) · [Set up Google Earth Engine](#7-set-up-google-earth-engine) · [Read satellite results](#8-read-satellite-results) · [Fix a problem](#9-fix-a-problem)

## 1. Install CaneIQ

1. On your Android phone, open the [official CaneIQ release](https://github.com/RiteshGite/CaneIQ/releases/latest). Under **Assets**, tap **CaneIQ.apk**. Skip the source code files.
2. Open the downloaded file. If Android asks for permission to install from this source, check that you used the link above. Only allow the browser or file manager you used if you trust it. Tap **Install** or **Update**. You can turn that permission off again in Settings. See [Android installation help](https://support.google.com/android/answer/9457058).
3. Tap **Open**. On **Home**, use the language button at the top to choose English, Marathi or Hindi. Some setup screens are in English.
4. Allow location access while using the app if you want to find your position. You can also find a farm by searching the map. Allow camera access when you want to take a photo.

**Find this guide again.** On Home, tap the **ⓘ** button at the top. In **About**, tap **Farmer guide (English)** to open this page online. You can also read the **Disclaimer** and see your installed version at the bottom.

**When updating**, install the new APK over the old one. Your fields are saved on this phone. Uninstalling CaneIQ or clearing its storage can erase them. Google sign-in does not back them up.

## 2. Save your first field

1. Go to **Home → My Fields → Add New Field**. Turn on the internet so the map can load.
2. If you are standing in the field, tap the target button to centre the map on the blue dot. If you are elsewhere, tap the magnifying glass. Search for your village or enter coordinates in this order — latitude, then longitude, separated by a comma.
3. Check nearby roads, wells or paths. Use the map button to change between a street map and a satellite picture. Spread two fingers to zoom in until you can see the corners.
4. Tap **Draw Boundary**. Tap each corner **in order** as if you were walking around the field. Use at least three points. For a rectangular field, tap all four corners. Keep the lines from crossing. Use the curved arrow to undo a point.
5. Check the outline. Tap **Save Field**, enter a short name such as **East Well** and tap **Save**. The new field becomes the selected field.

Repeat for each plot. Give each one a different name so you can tell them apart.

## 3. Change or delete a field

- **Switch fields.** Tap the selected field name in **Home → Farm Overview** or **Insights** and choose another field. You can also tap a field in **My Fields**. Check the name above the weather before using the numbers. CaneIQ remembers your choice when you reopen it.
- **Correct an outline.** Save the corrected field with a new name first. Check the new outline in Insights before removing the old one.
- **Delete a field.** In **Home → My Fields**, tap the bin beside the field. Read the name in the message. Tap **Cancel** to keep it or **Delete** to remove the boundary and saved satellite result. You cannot undo this. If it was selected, check which field is now active. With no saved fields, weather uses the phone’s location if available.

## 4. Read Home and Forecast

**Current Weather** shows temperature, humidity, wind and cloud cover near the centre of the named field. Humidity tells you about moisture in the air. The **Irrigation Status** card estimates water in the soil, about 7 to 28 cm below the surface. Look for your field’s own row. Tap refresh to check again.

| What you see | What it means in CaneIQ |
| --- | --- |
| Critical | Below 20%. Check this field first. |
| Monitor | 20% to 30%. Check the soil and watch for changes. |
| Adequate | Above 30%. Check the actual soil before deciding to water. |
| Unavailable or a dash | There is no usable reading. It does not mean zero. |

These are estimates for the area. Nearby fields can show the same number even if only one was watered. **Check the soil in several places before deciding to irrigate.** The app cannot see when you ran your pump.

- **Forecast** shows up to four days. Check the field name, date, lowest and highest temperature, and humidity. A disease warning means the weather may suit that disease. Read **Preventive Measures** and look for signs in the field.
- **Latest Alerts** on Home lists warnings. Tap a warning for details. Keep checking your crop even on days with no warning.
- **Pest Information** lets you tap a picture to read about that pest. **Quick Actions** gives shortcuts to common tasks.

## 5. Scan a leaf

1. Open **Image Help**. Take a photo or choose one from your gallery. Use a clear picture of one sugarcane leaf in even light. Show the affected part and some healthy green tissue if possible.
2. Read the result and confidence. The scanner checks six groups — healthy, signs of nutrient deficiency, Mawa (aphids), other pest damage, rust and smut. It can miss other problems.
3. Below 65% confidence, the app warns that the result is uncertain. Tap **Retry** and use a clearer picture. A low score does not mean the crop is healthy.
4. Tap **Preventive Measures** or **Curative Measures** when shown to read more. If damage is spreading, show the plant and photos to a local agriculture officer. Confirm the cause before choosing a treatment.

The installed app can scan photos without internet. One photo cannot tell you the condition of the whole field.

## 6. Ask AI

1. Open **Ask AI** on a supported 64-bit Android phone. The first time, use Wi-Fi, keep about 800 MB free and tap **Download**. Keep the screen open while the phone downloads the answer tool (about 343 MB). If interrupted, tap **Resume download**.
2. Choose your field. Tap **Field readings** to check the figures and dates. Tap the refresh arrow to reload them when online. You can ask general questions without saving a field.
3. Tap a suggested question to send it immediately, or type a short question and tap the send arrow. Try **How can I check soil moisture by hand?** or **Why are my sugarcane leaves turning yellow?**
4. The screen shows **Preparing your answer…** while you wait. Words appear as the phone works. Tap **Stop** if needed. Ask one follow-up at a time.
5. Open the three-dot menu and tap **Clear chat** to see the questions again. Changing fields or leaving chat also starts a fresh conversation. **Remove model from phone** frees storage. You will need to download it again to chat.

You get five general questions. More appear when the app has a soil reading, a forecast or a saved satellite reading. To compare soil moisture, at least two fields need readings.

Answers are written on your phone. You need no key or Google login for chat. It can work offline after the download, but fresh weather needs internet. Chat remembers only the last two exchanges for follow-up questions. It cannot see your leaf photos or scan results. **Check any numbers against Field readings.** The answer may be wrong.

## 7. Set up Google Earth Engine

This optional feature uses satellite pictures to estimate how green your field was. You need a saved field, internet, Google Play services and a Google account with access to a registered project. A project is the name Google uses for a workspace that tracks satellite requests.

**Have a project from your college or group?** Ask its manager for the **Project ID** and access for the Google account on your phone. Skip to [Check access](#check-access). If you already see a saved result, go straight to [Read satellite results](#8-read-satellite-results).

### Register a project

A computer can make these one-time steps easier. You can also use your phone’s browser.

1. Sign in to Google with the account you plan to use on the phone. Open [Google Earth Engine registration](https://console.cloud.google.com/earth-engine/configuration).
2. Use the project picker at the top to select an existing project or choose **New Project**. For a new one, enter a name, choose your organisation if asked and tap **Create**. Select the new project when it is ready. See [Google’s project instructions](https://cloud.google.com/resource-manager/docs/creating-managing-projects).
3. Copy the **Project ID** from the project picker. It may look like `east-field-123456`. Use your own ID. The display name, project number and email address will not work in that box.
4. Return to the [Earth Engine configuration page](https://console.cloud.google.com/earth-engine/configuration) with that project selected. Start registration. Choose the type of organisation or individual that fits you. Explain how you will use the satellite data and answer Google’s eligibility questions.
5. Choose the plan that matches your actual use. Free noncommercial access is only for eligible work. Farming for business may require a commercial plan. **If asked for payment or billing details, stop and check the terms and costs with the project owner before continuing.** You can skip satellite analysis and still use the other screens.
6. Complete the required checks and submit the registration. Confirm that Google shows the project as registered. Open the [Earth Engine API page](https://console.cloud.google.com/apis/library/earthengine.googleapis.com) for the same project. If it offers **Enable**, ask the project owner to enable it or do so if you manage the project. See [Google’s Earth Engine registration guide](https://developers.google.com/earth-engine/guides/access).

### Check access

Two separate checks can affect sign-in.

- **Project access.** The owner must allow your Google account to use the project. If permission is missing, show them the [Google permissions guide](https://developers.google.com/earth-engine/guides/access_control). The usual roles are **Earth Engine Resource Viewer** and **Service Usage Consumer**.
- **App access.** If CaneIQ’s Google sign-in is in testing, ask the CaneIQ organiser to add your Google email to the app’s test users. This is separate from registering your project. Google may ask you to sign in again after seven days in [testing mode](https://support.google.com/cloud/answer/15549945).

### Sign in on your phone

1. Open **CaneIQ → Insights**. Select the field and scroll to **Satellite insights**.
2. Tap **Set up Earth Engine**. Enter the **Cloud project ID** you copied. Tap **Save**. If an ID is already shown, tap it to review the setting.
3. Tap **Analyze with Google**. Choose the same account that has permission. Review the Google screen and approve Earth Engine read access only if you recognise the app and agree. If Google blocks access, check with the organiser.
4. Wait for a date and a number labelled **NDVI**. Each analysis sends this field’s boundary to Google and uses part of the project’s allowance.

You only enter a project ID in CaneIQ. **Never paste a password, verification code, API key or private file into the app or chat.** You do not need to create a developer login client.

## 8. Read satellite results

**NDVI** is a number that describes how green the field looked in a satellite picture. Look at the **observation date first**. It may be several days or weeks old.

- The map colour shows one average for the whole outline. Below **0.4**, CaneIQ flags the field for a closer look. A newly planted or recently cut field can also have a low reading. Walk the plot to see what changed.
- CaneIQ looks back up to 90 days for a suitable picture. Clouds or a very small field can leave no useful reading. Try again later.
- Reopening Insights shows the last successful result for that field. Tap **Refresh analysis** to request a new one. If it fails, you may still see an older result. Check the date.
- To change accounts, tap the account icon beside the analysis button. To disconnect the project, tap the project ID and choose **Forget project**. Changing or forgetting a project clears saved satellite results for all fields. You can also remove permission in [Google Account connections](https://myaccount.google.com/connections).

## 9. Fix a problem

| Problem | Try this |
| --- | --- |
| Map opens far from the farm | Search for the village, zoom in and check roads. The blue dot follows the phone. |
| Weather is missing or looks wrong | Check the selected field, internet and refresh button. With no field, turn on location or save a field. |
| Insights is empty | Save a boundary first. A field outline alone means you still need a satellite result. |
| Google closes after you pick an account | Check [both kinds of access](#check-access), update Google Play services and try the official APK. If it still fails, tell the organiser what appeared after account selection. |
| Project denied or not registered | Check the ID, selected Google account, registration and API for that same project. |
| Quota reached | The project has used its allowance. Wait or ask the owner when it resets. |
| Camera will not open | Check **Android Settings → Apps → CaneIQ → Permissions → Camera**, then reopen Image Help. |
| Chat download stops or answers are slow | Check free space and Wi-Fi. Resume the download. Close other apps and try a shorter question. |
| A field is missing on a different phone | Fields stay on the original phone. Draw the boundary again on the new one. |

**Your information.** Field names and outlines stay in the app’s storage. Online weather uses the field centre or your phone location. A place search sends the place name to a search service. The map loads pictures of the area from map providers. Google receives the selected boundary when you request satellite analysis. The Android release processes leaf photos and chat answers on the phone.
