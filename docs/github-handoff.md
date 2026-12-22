# Share the lab with member B

## Publish

Create an empty private repository on GitHub and invite your teammate under Settings → Collaborators. From the project folder, run the following commands. Replace the example URL with your repository URL.

```powershell
git status
git add .
git diff --cached --stat
git commit -m "Complete Part A and add lab setup for Part B"
git branch -M main
git remote add origin https://github.com/USERNAME/REPOSITORY.git
git push -u origin main
```

Review the staged files before committing. Do not commit `.env.oracle-password`, passwords, Docker volumes or RMAN backup files. The password file and backup file extensions are ignored by Git. If `origin` already exists, inspect it with `git remote -v` before changing it.

## Set up a separate lab on member B's computer

Install Git and Docker Desktop, start Docker, then clone the repository. Replace the URL and folder name with the actual values.

```powershell
git clone https://github.com/USERNAME/REPOSITORY.git
cd REPOSITORY
powershell -ExecutionPolicy Bypass -File .\setup\start-lab.ps1
docker logs -f oracle-lab
```

Wait for Oracle to report that the database is ready, then press Ctrl+C to stop following the logs. Run the initializer once on the fresh lab:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup\initialize-lab.ps1
```

Choose and remember a local LAB_APP password when prompted. The initializer creates the account, both tables and 100 rows per table using the synthetic reference values. It stops if LAB_APP already exists. Do not rerun it on an existing lab.

Member B can connect with `docker exec -it oracle-lab sqlplus / as sysdba` and switch to `FREEPDB1` with `ALTER SESSION SET CONTAINER=FREEPDB1;`. Use a separate test account for activity and confinement tests.

GitHub shares the project files. Each teammate runs their own Docker database. The initializer recreates the sample data and does not reproduce the RMAN restore environment. The Part A evidence is in `evidence/` and `rapport/validation-restauration.md`.
