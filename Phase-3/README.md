Wasla -> phase 3
in this phase we deployed our Wasla project on OpenShift using the container images we created in Phase 2 where We deployed the database, backend, and frontend, then created a route so the website can be accessed online.

Required tools:
1) OpenShift Developer Sandbox account
2) OpenShift CLI (oc)
3) we used vs code
4) terminal of vs code 
5) waslsa files 

Connect to OpenShift:

first we opened the Red Hat Developer Sandbox website and logged into our account.
after that we opened the OpenShift console and found our project called ranahamdi-dev. this is where our application will run.
we downloaded OpenShift CLI (oc) for Windows and extracted it.
then from the OpenShift website we clicked on our username -> Copy login command and copied the command into PowerShell to connect to our OpenShift server.

oc login --token=YOUR_TOKEN --server=https://api.rm2.thpm.p1.openshiftapps.com:6443
we replace YOUR_TOKEN with the token from our OpenShift account.

after logging in we selected our project using:
oc project ranahamdi-dev

to check that we are connected to the correct account and project we used:
oc whoami
oc project
the first command shows our username and the second shows our selected project.