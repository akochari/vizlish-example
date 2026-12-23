# Select base image (can be ubuntu, python, shiny etc)
FROM python:3.14-slim

# Create user name and home directory variables. 
# The variables are later used as $USER and $HOME. 
ENV USER=username
ENV HOME=/home/$USER

# Add user to system
RUN useradd -m -u 1000 $USER

# Set working directory (this is where the code should go)
WORKDIR $HOME/app

# Update system and install dependencies.
RUN apt-get update && apt-get install --no-install-recommends -y \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copy code and start script (this will place the files in home/username/)
RUN mkdir $HOME/app/example-projects $HOME/app/projects
COPY example-projects $HOME/app/example-projects/
COPY app.py $HOME/app/app.py
COPY start-script.sh $HOME/app/start-script.sh

RUN pip install --no-cache-dir https://github.com/Rishit-Reddy/vizlish/releases/download/v0.1.0b1/vizlish-0.1.0b1-py3-none-any.whl     && chmod +x start-script.sh     && chown -R $USER:$USER $HOME     && rm -rf /var/lib/apt/lists/*

USER $USER
EXPOSE 8501

ENTRYPOINT ["./start-script.sh"]