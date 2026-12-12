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


Create the database:

1) we opened OpenShift -> Ecosystem -> Software Catalog and searched for PostgreSQL.
2) we selected PostgreSQL with persistent storage so our data won't be lost when the container restarts.
3) we clicked Instantiate Template and entered:

- Service name: `database`
- Username: `wasla_user`
- Password: from `secrets/db_password.txt`
- Database name: `wasla_db`
- Storage: `1Gi`
- PostgreSQL version: `15-el9`

4) after creating it, we checked that the database pod was running using:

`oc get pods`

5) the database was empty so we needed to create our four tables.
we opened OpenShift -> Workloads -> Pods -> database pod -> Terminal,then we opened PostgreSQL using:
psql -U wasla_user -d wasla_db

6) after that we copied the SQL code from Database/init.sql and pasted it into the PostgreSQL terminal to create our tables.
to check that the tables were created we used:
\dt
this showed our four tables: users, orders, courier_assignments, and order_status_history.

Connect the backend to the database:

after creating the database we needed to connect our Go backend to it so for that we created a Secret in OpenShift called wasla-backend-secrets.
the Secret contains two things:
DATABASE_URL -> the database connection from our Phase 2 secrets/db_secret.txt file, but we changed the hostname from wasla-db to database.
JWT_SECRET -> from our Phase 2 secrets/jwt_secret.txt file.

we used this Secret in our backend.yaml file so the backend can read these values when it starts.

to create the secret we can open OpenShift -> Workloads -> Secrets -> Create -> Key/value Secret.
we name it `wasla-backend-secrets` and add two keys:
1) `DATABASE_URL` -> our PostgreSQL connection address using `database` as the hostname.
2) `JWT_SECRET` -> the value from our Phase 2 jwt_secret.txt file.
then we save the secret before deploying the backend.

Deploy the backend and frontend:

1) first open our Wasla-Phase-2 folder in VS Code and open its terminal.
2) make sure we are logged into OpenShift and have selected our project.
3) inside the Phase-3 folder we have a file called backend.yaml. this file tells OpenShift to run our Go backend using the image `mayas20/backend-image:v2`.
it also creates a service called `backend-cont` so the frontend can communicate with the backend.
4) to deploy the backend we write this command in the terminal:
`oc apply -f Phase-3/backend.yaml`
this command reads backend.yaml and creates the backend deployment and service on OpenShift.

5) then we open frontend.yaml which is also inside Phase-3.
this file tells OpenShift to run our Angular frontend using the image `ranahamdi123/wasla-frontend:phase2`.
it also creates a service called `wasla-frontend` so we can connect our website to a public route.

6) to deploy the frontend we write:
`oc apply -f Phase-3/frontend.yaml`
7) after deploying both of them we check if our database, backend and frontend are running using:
`oc get pods`

Create the route:
1) after deploying the frontend we need to make our website accessible online.
2) inside Phase-3 we have route.yaml which contains the settings for our public website link and HTTPS.
3) we create the route using:
`oc apply -f Phase-3/route.yaml`
4) then we write:
`oc get routes`
this shows the website address that OpenShift created for us.
5) we copy the website address and open it in the browser.

Notes:
1) we used the same backend and frontend images from phase 2.
2) for the database we used PostgreSQL from the OpenShift catalog.


