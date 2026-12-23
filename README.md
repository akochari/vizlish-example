# One site for all projects

A home page that lists every project, and one page per project. Made to run as one app on [SciLifeLab Serve](https://serve.scilifelab.se/). Below are the instructions for how to create a Docker image and how to add a new app to SciLifeLab Serve.

Serve does not allow sensitive data. Only put data on it that you could publish with the paper.

## How the app folders are structured

```
├── app.py              the home page, and one page per project
├── example-projects/   project with made-up data
└── projects/           real projects go here (add to this folder)
    ├── organ-gwas/
    │   ├── study.yaml
    │   └── Volumes/...
    └── liver-study/
        ├── study.yaml
        └── ...
```

`app.py` looks in the `projects/` folder beside it and makes one page for each
folder it finds there. Each project is a folder with a `study.yaml` and its data
files. The paths in a `study.yaml` must stay inside its own folder. If 
`projects/` is empty or does not contain a subfolder with a `study.yaml`, the app defaults to showing an example project from the `example-projects/` folder.

## Run it on your computer

Needs Python 3.10 or newer.

```bash
pip install https://github.com/Rishit-Reddy/vizlish/releases/download/v0.1.0b1/vizlish-0.1.0b1-py3-none-any.whl
vizlish run app.py
```

Open the address it prints. You see the two example projects.

## How this repository is structured

In addition to the app file and examples as described above, here we also have `Dockerfile` and `start-script.sh` which are needed to build a Docker image suitable for SciLifeLab Serve.

### Building a Docker image locally

To build a Docker image locally, navigate to the home folder where Dockerfile is and run the following (do not forget the dot at the end):

```bash
docker build --platform linux/amd64 -t <your-dockerhub-username>/<app-name>:<app-version> .
```

To run this image locally and see the example project only:
```bash
docker run --rm -it -p 8501:8501 <your-dockerhub-username>/<app-name>:<app-version>
```

To run this image locally and be able to add your own project to be displayed by the app, run it with a mounted folder from your own computer:

```bash
docker run --rm -it -p 8501:8501 \
  --mount "type=bind,source=${PWD}/<example-local-projects-folder>,target=/home/username/app/projects" \
  <your-dockerhub-username>/<app-name>:<app-version>
```

Then you can put your project subfolder into your local projects folder.

You can push this Docker image to DockerHub manually to later use it on SciLifeLab Serve, or you can use an automatically built and published image from GitHub (as described in the next section)

### Building a Docker image on GitHub

The GitHub workflow under `.github/workflows/docker-image-ghcr.yml` will build a Docker image suitable for SciLifeLab Serve automatically on every change to the main branch. This Docker image can then be used directly.

## Add a project on SciLifeLab Serve

On SciLifeLab Serve the project subfolder(s) need to go into `project-vol` that is available through the File Manager (it will result in the same behavior as when you use it locally and put your subfolder under `projects/`). Reload the home page to see the project at `/<subfolder name>` (for example `/organ-gwas`). To delete the project from the app you need to delete the corresponding subfolder. 

If a `study.yaml` has a mistake, the home page marks that project and its page shows what to fix; the other projects stay up.

## How to add an app with your project(s) on SciLifeLab Serve

These instructions are valid as of December 2026. Keep in mind that the functionality/interface of SciLifeLab Serve may change over time, check the documentation of SciLifeLab Serve for any issues in the future.

### Step 1. Create and publish a Docker image based on this repository
As described above.

### Step 2. Create a project on SciLifeLab Serve
You need to have an account on SciLifeLab Serve for that. Create a default project and if needed invite your project members (from your project dashboard go to Settings -> Access).

### Step 3. Add a mount path for the project
From your project dashboard, go to Settings -> Storage. There add a new Mount path: `/home/username/app/projects`. Press save.

### Step 4. Create a new app
From your project dashboard, press "Create" under the Custom app option. Under configuration, add the following:
- Subdomain: subdomain under which you wish your app to be available.
- Mount path: select the newly created `/home/username/app/projects`.
- Hardware: keep default
- Port: 8501
- Image: the Docker image that you created in Step 1. Either on DockerHub or on GitHub.

Fill out the rest of form as well as you can. This information will be publicly available when you make your app public.

### Step 5. Check that the app works with example data
When the app has been added, you should be able to go to the URL of your app and see the example project in there.

### Step 6. Upload your project(s) and data
From your project dashboard, press "Create" under the File Manager option. Then press "Activate". Wait for the File Manager to start.

Go into the File Manager, navigate to the "project-vol" folder. Treat it as your `projects` folder. Every project here needs to be a subfolder. You can either upload a whole subfolder or create a new subfolder and upload files separately. Once you have your subfolder(s) here, you should be able to go into the URL of your app and see your real projects instead of the example.

Keep in mind that we do heavy caching on SciLifeLab Serve so once you upload a folder with specific files, it will be cached by the application and then you won't necessarily be able to see updates. It's best to create a completely new subfolder within "project-vol" if you want to make a change in your project.