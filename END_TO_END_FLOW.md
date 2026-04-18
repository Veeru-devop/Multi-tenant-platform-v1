# The End-to-End Workflow (In Plain English)

This document explains what is happening under the hood of your DevSecOps Multi-Tenant Platform, broken down into simple steps starting from the moment a developer types some code, until the moment a user accesses the website.

---

## 1. You Write Code
You sit down at your laptop and open the `my-tenant-plugin.php` file. You make some changes to the plugin, maybe adding a new feature or fixing a bug. You update the header inside the file to say `Version: 11.0.0`. 

Once you are happy with the changes, you open your terminal and type:
```bash
git add .
git commit -m "Added my new feature"
git push origin master
```

## 2. The "Watcher" Notices Your Code
You don't have GitHub Actions available because everything is running locally on your computer. So, how does the system know you pushed code? 

There is an invisible worker in your system called the **`pipeline_watcher` container**. It wakes up every 10 seconds, quietly checks the local "remote" repository (`.github-remote.git`), and says: *"Hey, did the developer push any new code?"*
When it sees your new `11.0.0` commit, it immediately triggers the Deployment script (`pipeline.sh`).

## 3. The Security Check-Up
Before your code is allowed to reach your live websites, the system forces it through a rigorous 3-step security gauntlet to make sure you didn't accidentally include bugs or passwords.

* **Step 1 (PHP Lint)**: The system checks your code for basic syntax errors like missing semicolons. If you missed one, it stops the deployment instantly.
* **Step 2 (Trivy Scan)**: A specialized security container spins up, scans your raw files for accidentally hardcoded AWS/Database passwords or massive exploits, and reports `Clean`.
* **Step 3 (OWASP)** *(Currently Disabled for Speed)*: It can scan the internet to ensure none of the libraries you imported are actively compromised.

## 4. Packing the Suitcase (Build Artifact)
Now that your code is certified as safe, the system automatically opens your PHP file, reads `Version: 11.0.0`, and uses that to generate a clean, zipped folder named `my-tenant-plugin-v11.0.0.zip`. This is saved in your `/build` folder forever so you always have a backup of the exact thing you deployed!

## 5. Instant Deployment
The system then forcefully injects your unzipped plugin code directly into the active file systems of **Tenant 1** and **Tenant 2** simultaneously. Your code is now live. All of this (Steps 2 through 5) happened automatically in under *5 seconds* just because you typed `git push`!

---

## 6. The User Visits the Website
A client types `http://tenant1.localhost` into their web browser. 

Their browser request hits **Nginx** (the Reverse Proxy). You can think of Nginx like a hotel receptionist.
1. Nginx asks: *"Who are you looking for?"*
2. The browser says: *"Tenant 1."*
3. Nginx privately points the browser to the isolated `tenant1_wordpress` container running safely in the back room.
(If they had asked for Tenant 2, Nginx would have pointed them to the completely separate `tenant2_wordpress` room).

## 7. The Security Guards (Monitoring)
While all of this is happening, you have a completely autonomous monitoring stack keeping an eye on the building.
- **Prometheus** pings the websites and databases every 5 seconds asking *"Are you alive? Are you slow?"* 
- **Grafana** automatically takes all those answers and draws them onto a pretty dashboard (`http://grafana.localhost`).

If the database ever crashes, Grafana turns red immediately because Prometheus realized the database stopped answering its pings!
