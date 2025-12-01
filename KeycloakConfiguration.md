# Keycloak Configuration

Keycloak is the single-sign-on (SSO) solution used by OpenC3 to define user accounts and assign roles to users.  This section of the document will cover how to define these settings for your project.

## Initial Configuration

Connect to keycloak at `http(s)://<DOMAIN>/auth/admin/master/console`. Where domain in a locally deployed instance is `localhost:2900` but in a cloud environment is whatever you set your helm chart `global:domain` value to. You should see the following:

![Keycloak Signin](images/keycloak_signin.png)

Sign in with the default admin credentials: admin/admin

You notice a banner that says "You are logged in as a temporary admin user. …"

![Keycloak Temp Admin](images/keycloak_temp_admin.png)

The default admin user is temporary so to create a permanent admin you need to create a new User and apply the admin role. Click Users, then Add user. Create a local administrator user with a username (note it must be unique) and click Create. In the following screenshot I named my admin 'keycloak'.

![Keycloak Create Admin](images/keycloak_create_admin.png)

Click Credentials, Set password, and enter a new password for the user. This password is unique to your Keycloak installation and OpenC3 can not recover it. Remember it! Change the Temporary select to Off.

Under Role mapping click Assign role. Change the filter drop down to "Filter by realm roles" and click Admin.

![Keycloak Assign Roles](images/keycloak_assign_role.png)

At this point you can logout and login as the new user and then delete the temporary admin role.

## Updating the Redirect URL

The default OpenC3 realm defines only one valid redirect url: `http://localhost:2900/*`. If you've changed to a custom domain and/or enabled SSL then you must update this value.

Click Manage realms and click the openc3 realm. Click 'Clients', click 'api' and find 'Valid redirect URIs'. Set this value to your domain, e.g. `https://mydomain.com/*`.

![Keycloak Redirect URL](images/keycloak_redirect_url.png)

Then select the `grafana` client. Change all references to `http://localhost:2900` to your correct schema/hostname/port.

## Adding User Federation or Identity Providers

Keycloak can add User Federation to Kerberos or LDAP (Active Directory) or Identity Providers such as GitHub, GitLab, or an OpenID provider. Detailed instructions are included for providers tested by OpenC3 but you are free to connect to any provider you wish to allow authentication.

### Local Active Directory Integration

If you have an on-prem Active Directory installation you can integrate with LDAP and allow sign on for all your existing users. It is highly recommended that you read the official Keycloak documentation at https://www.keycloak.org/docs/latest/server_admin/#_ldap.

To start, under 'Configure' click 'User federation' and then 'Add Ldap providers'.

![Keycloak LDAP](images/keycloak_ldap.png)

Enter the Connection URL which should be of the form `ldaps://LDAP_HOST:636` (for secure connection) or simply `ldap://LDAP_HOST:636`. Click 'Test connection' when you have entered the URL for your LDAP server.

Open an Administrator command prompt on your local machine and type `dsquery user -name administrator` to get the Bind DN and Users DN values.

![Keycloak Bind](images/keycloak_bind.png)

Next enter the password for the admin user of your Active Directory and click 'Test authentication' to ensure a successful connection.

![Active Directory Admin](images/ad_admin.png)

The 'LDAP Searching and updating' and 'Synchronization settings' sections are going to be specific to your personal Active Directory installation and preferences. Please click each of the question mark '?' circles to get more information about the settings that affect your own installation (also see https://www.keycloak.org/docs/latest/server_admin/#_ldap).

Click Save and navigate to `http://localhost:2900/`. You should see a login prompt when you can enter your Active Directory credentials which will redirect you to OpenC3 Enterprise.

![COSMOS Signin](images/cosmos_signin.png)

### OpenID Connect to Azure Active Directory

In Azure search for 'Azure Active Directory'. Click the 'App registrations'. Click New registration.

![Azure New Registration](images/azure_new_registration.png)

Create a name (e.g. 'OpenC3Enterprise') and typically you want to select Single tenant. Leave the Redirect URI blank for now and Register.

Select the App registration and Click 'Certificates & secrets'. Click New client secret.

![Azure New Secret](images/azure_new_secret.png)

Create a description (e.g. 'keycloak') and set the Expiration date to 1 year. NOTE! Leave this page open when you click Add because once you navigate away you can not retrieve the secret!

Go back to Keycloak and under 'Configure' click 'Identity providers' and click 'OpenID Connect v1.0'.

![Keycloak OpenID Connect](images/keycloak_openid_connect.png)

For the Alias enter 'azure'. 'Display name' will be what the user sees to login, e.g. ''OpenC3 Azure AD'. Scroll down and enter the Secret Value (not the ID) into the Client Secret field.

Go back to Azure and click on the Overview link. Then click the Endpoint link which should bring up the Endpoints list.

![Azure Endpoints](images/azure_endpoints.png)

Copy the 'OpenID Connect metadata document' URI to the 'Discovery endpoint' field in Keycloak. Close the Endpoints in Azure. Finally copy the 'Application (client) ID' from the Azure Overview screen into the Keycloak 'Client ID' field.

In Keycloak, click the new 'azure' identity provider. Scroll down and click Advanced. Change prompt to 'Login'. You may also want to check 'Trust Email' in the Advanced settings.

Now if you visit http://localhost:2900/ you should see a login prompt for regular users and a sign in link for our new Azure AD.

![COSMOS AD Signin](images/cosmos_ad_signin.png)

Clicking the bottom button should redirect to a Microsoft login where you enter your Email as defined by the users in Active Directory. Successfully authenticating should redirect you to the root Enterprise page.

![Microsoft Signin](images/microsoft_signin.png)

## Adding Users and Assigning Roles

If you want additional users outside of a User Federation or Identify Provider you can use the following instructions.

Click 'Users' and 'Create New Users'. Set the username, set the First name, Last name and Create. Click the 'Credentials' tab and 'Set password' to whatever password you want to use. Uncheck the Temporary box.

Click the 'Role mapping' tab and 'Assign role'. Change the drop down to 'Filter by realm roles'. Check the role(s) that you want to assign to the user (e.g. ALLSCOPES__viewer) and Assign. See the next section for more information about roles and permissions.

> [!IMPORTANT] - Any user that needs to be able to run scripts or set up any background activities (like in Calendar), needs to be given the “offline_access” role.

### Understanding COSMOS Enterprise Roles and Permissions

| Keyword    | Description |
| -------    | ----------- |
| Scope      | Unique environment within an COSMOS Enterprise installation |
| Role       | Named collection of permissions |
| Permission | Grants the right to use specific APIs |

Users are assigned roles which give them permissions. The only way to give permissions to a user is through a role.

#### Permissions

A role provides a collection of permissions from the following choices:

| Role        | Description |
| ----        | ----------- |
| system      | View overall system information such as interfaces/routers. This permission is required. |
| system_set  | connect/disconnect interfaces/routers |
| tlm         | View telemetry |
| tlm_set     | Use set_tlm, override_tlm, inject_tlm and similar apis |
| cmd_info    | View commands |
| cmd_raw     | Send raw commands and raw data to interfaces (bypassing conversions). Requires cmd_info. |
| cmd         | Send commands. Requires cmd_info. |
| admin       | Take actions in the admin tool |
| superadmin  | Create scopes in the admin tool |
| script_view | View scripts |
| script_edit | Edit scripts. Requires script_view. |
| script_run  | Run scripts. Requires script_view. |

#### Roles

We have three built in roles:

| Name | Description | Effective Permissions |
| ---- | ----------- | --------------------- |
| viewer | Can only view telemetry | system, tlm, cmd_info, script_view |
| runner | Can send commands and run scripts (but not edit scripts) | system, tlm, cmd, cmd_raw, cmd_info, script_view, script_run |
| operator | Can do everything but Admin activities | system, system_set, tlm, tlm_set, cmd_info, cmd_raw, cmd, script_view, script_edit, script_run |
| admin | Can do everything and use the Admin tool | system, system_set, tlm, tlm_set, cmd_info, cmd_raw, cmd, script_view, script_edit, script_run, admin<br/>Also gains superadmin if assigned to ALLSCOPES in Keycloak |

Custom roles can be created in the OpenC3 Admin tool where you give the Role a name, and then assign it permissions.

Users are defined in Keycloak, and roles are assigned to users in Keycloak.   The roles assigned in Keycloak can be limited to a specific scope.  In Keycloak you only have to define the name of each role like SCOPENAME__ROLENAME, and then they can be assigned.  ALLSCOPES is a special scope name that handles every scope.

> [!IMPORTANT] There is a special Keycloak role called "offline_access" that must also be assigned to all users that can run scripts, or schedule any tasks in the future.  This is an OpenID Connect role that allows for creating long-lived tokens.

### Defining Custom Roles

Custom roles are global to a COSMOS installation, and therefore require superadmin permission to create. They can be used to limit a user to a specific set of permissions, with specificity down to the packet level.  For example, a user can be given the “cmd” permission, but it can be restricted to a single target, or even a specific set of commands.

To define custom roles, navigate to the OpenC3 Admin Roles Tab.   From there enter the name for the new role.  Note that the role name is case sensitive and can not contain spaces. We recommend lowercase role names. Then press the Add button.

Once the role has been added, press the Edit (pencil icon) button next to the new role.   This will open the role’s editor.

![Role Editor](images/role_editor.png)

From the editor you can add and remove permissions from the custom role.   Always remember that being too restrictive can prevent users from effectively using the system.

### Adding Custom Roles to Keycloak

After creating a custom role in the COSMOS Admin tool, you need to add it to Keycloak.  Login to Keycloak as the Keycloak admin, and select the Openc3 Realm.   Select “Realm Roles” then press “Create role”.

Role names in Keycloak also include the name of the applicable scope, or ALLSCOPES.   The role name should be specified as SCOPENAME, two underscores, and ROLENAME, e.g. ALLSCOPES__operator, or DEFAULT__approver. Remember that scope names are always uppercase, but role names can have any case.  Once you have typed in the scope and rolename combination, press Save.

Roles are assigned to users by navigating to the Users section, clicking a users name, then clicking the Role mapping tab, and the Assign role button.

![Keycloak Role Mapping](images/keycloak_role_mapping.png)

### Creating OpenC3 Realm (Reference)

OpenC3 has preconfigured the realm with most of the settings you need. This section is for reference only and identifies how these settings were created.

Click Manage Realm and then click "Create realm"

![Keycloak Create Realm](images/keycloak_create_realm.png)

Set the name to 'openc3' and Create.

You should now have an 'Openc3' realm instead of 'Master'. Select 'Openc3' and click 'Realm Roles'. Click 'Create Role' and create roles with the following names:

```
ALLSCOPES__admin
ALLSCOPES__approver
ALLSCOPES__operator
ALLSCOPES__runner
ALLSCOPES__viewer
```

Click default-roles-openc3 and remove all existing roles.

![Keycloak Remove Roles](images/keycloak_remove_roles.png)

Click 'Add Role' and add the ALLSCOPES__viewer role to default-roles-openc3

![Keycloak Add Roles](images/keycloak_add_roles.png)

Click 'Clients', 'Create Client' and configure a client called 'api' for the OpenC3 API. Ensure the client ID is set to the value assigned to OPENC3_API_CLIENT in the .env file.

![Keycloak Create Client](images/keycloak_create_client.png)

Click Next and check "Direct access grants". Click Next and set the "Valid redirect URIs" box to "http://localhost:2900/*". Enter a plus '+' character for the 'Valid post logout redirect URIs' field. Click Save.

Click 'Users' and 'Create New Users'. Set the username to the value assigned to OPENC3_API_USER in the .env file and Create.

Click the 'Credentials' tab and 'Set password' to the value assigned to OPENC3_API_PASSWORD in the .env file. Uncheck the Temporary box.

Click the 'Role mapping' tab and 'Assign role'. Check the ALLSCOPES__operator role and Assign.
