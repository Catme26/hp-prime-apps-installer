# HP Prime App Manager 🧮

A modern Windows desktop utility built with **PowerShell (WPF/XAML)** to seamlessly manage, transfer, and install custom application directories (`.hpappdir`) onto the **HP Prime Graphing Calculator**.

This version is fully translated into English and compiled into a standalone `.exe` using **ps1toexe** for a native, configuration-free user experience.

---

## ✨ Features

- **Automated Multi-App Installation:** Batch detects and deploys multiple `.hpappdir` application folders simultaneously.
- **WPF Graphical Interface:** Clean, native Windows UI styled with customized vector icons.
- **App Management & Deletion:** View currently installed apps on your calculator directly from the UI and safely remove them with a single click.
- **Quick Directory Access:** Instant shortcut to open the emulator/calculator application folder in Windows Explorer.
- **Bypass Execution Policies:** Runs seamlessly without requiring users to modify their system's PowerShell security or execution policies.

---

## 🛠️ Built With

- **PowerShell** - Advanced scripting framework utilizing STA mode for background handling.
- **WPF (XAML)** - Windows Presentation Foundation for building a responsive, clean interface.
- **ps1toexe** - Used to bundle the `.ps1` file into a standalone Windows executable (`.exe`).

---

## 🚀 How to Use (For Users)

1. Head over to the **Releases** section on the right and download the latest compiled `HP_Prime_App_Manager.exe`.
2. Connect your HP Prime calculator or open your virtual emulator on your PC.
3. Launch the application.
4. Click **Browse...** and select the folder where your new `.hpappdir` apps are located.
5. Click **Install All Found Apps** to deploy them instantly.
6. To remove an application, select it from the dropdown menu under *Installed Applications* and click **Delete Selected App From Calculator**.

---

## 📦 Compilation / Build Notes (For Developers)

If you are modifying the source script and want to recompile it into an executable yourself using **ps1toexe**:

1. Make sure to compile it as a **Windows Forms / WPF (Invisible Console)** application to hide the black CMD window.
2. Ensure you enable the **STA (Single Threaded Apartment)** option during conversion so the WPF threading logic executes correctly.

---

## 📄 License

This project is open-source and licensed under the **MIT License** - feel free to use, modify, and distribute it.
