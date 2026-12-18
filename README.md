# reposis-common

This is a collection of common code used by the reposis projects.

## Installation Instructions

* run `mvn clean install`
* copy jar to ~/.mycore/(dev-)mir/lib/

## Stylesheet Locations

Stylesheets of reposis-common are located in `xslt/rep/`, overrides of MIR stylesheets in `xslt/mir/` at the MIR path
and overrides of MyCoRe stylesheets directly in `xslt/`. With 2026.12 the following stylesheets were moved; projects
have to update references and own overrides:

| Old | New |
|-----|-----|
| `xslt/common-solr.xsl` | `xslt/rep/solr/indexing/fields.xsl` |
| `xslt/response-WKT.xsl` | `xslt/rep/solr/response/wkt.xsl` |
| `xslt/functions/repgeoutils.xsl` | `xslt/rep/functions/repgeoutils.xsl` |
| `xslt/e-mail-contact.xsl` | `xslt/rep/mail/contact.xsl` |
| `xslt/rep-layout-utils.xsl` | `xslt/rep/layout/utils.xsl` |
| `xslt/sitelinks-page.xsl` | `xslt/rep/sitelinks/page.xsl` |
| `xslt/metadata/rep-codemeta-metadata.xsl` | `xslt/rep/object-page/boxes/codemeta.xsl` |
| `xslt/metadata/rep-metadata-utils.xsl` | `xslt/rep/object-page/boxes/utils.xsl` |
| `xslt/mycoreobject2codemeta-jsonld.xsl` | `xslt/rep/codemeta/mycoreobject2jsonld.xsl` |
| `xslt/codemeta-jsonld2rdf.xsl` | `xslt/rep/codemeta/jsonld2rdf.xsl` |
| `xslt/migration/fix-subject-topics-split.xsl` | `xslt/rep/migration/fix-subject-topics-split.xsl` |
| `xslt/mir/layout/error.xsl` | `xslt/rep/layout/error.xsl` |

Contact forms have to use `<input type="hidden" name="transformer" value="e-mail-contact" />` instead of the
deprecated `name="xsl"`, which loads `xslt/e-mail-contact.xsl` directly. The transformers `e-mail-contact`,
`response-WKT` and `sitelinks-page` are configured with `MCR.ContentTransformer.{id}.Stylesheet`, a project
overrides them with this property.

## Features


### Solr Facet Time Bar

The Solr Facet Time Bar is a component that allows to display a time bar for Solr range facet. It´s intended to be displayed
in the response-mir.xsl.

```xslt
<xsl:variable name="timebarField" select="'fdrwiso.mods.period_of_reference'"/>
<div class="card">
    <div class="card-header" data-toggle="collapse-next">
        <h3 class="card-title">
            <xsl:value-of select="i18n:translate('mir.search_facet.date.period_of_reference')"/>
        </h3>
    </div>
    <div class="card-body collapse show">
        <script src="{$WebApplicationBaseURL}js/timebar.js" type="text/javascript"></script>
        <div data-timebar="true"
             data-timebar-height="100"
             data-search-field="{$timebarField}"
             data-timebar-start="0001-01-01T00:00:00Z"
             data-timebar-end="NOW"
             data-timebar-gap="+1YEAR"
             data-timebar-mincount="1"
        >
        </div>
    </div>
/div>
```

In the example the Variable `timebarField` is used to define the Solr field that should be used for the time bar. The field needs to have the type `date_range`:

```json
[
  {
    "add-field-type": {
      "name": "date_range_fdrwiso",
      "class": "solr.DateRangeField"
    }
  },
  {
    "add-field": {
      "name": "fdrwiso.mods.period_of_reference",
      "type": "date_range_fdrwiso",
      "multiValued": false
    }
  }
]
```

The attributes of the div will be translated to Solr parameters. The following parameters are supported:

| Attribute                  | SOLR Parameter or Description                               | Default              |
|----------------------------|-------------------------------------------------------------|----------------------|
| data-timebar-start         | facet.range.start                                           | 0001-01-01T00:00:00Z |
| data-timebar-end           | facet.range.end                                             | NOW                  |
| data-timebar-gap           | facet.range.gap                                             | +1YEAR               |
| data-timebar-mincount      | facet.mincount                                              | 1                    |
| data-timebar-height        | the height in PX of the Canvas                              | 100                  |
| data-timebar-show-on-ready | selector of elements to show when data is loaded, see below |                      |
| data-timebar-facet         | `field` counts with facet.field instead of facet.range      | range                |

With `data-timebar-facet="field"` the search field must hold the year as number, e.g. `mods.yearIssued`. The time bar
counts with one facet.field request and filters with `field:[from TO to]`; start, end and gap are not used. This is
much cheaper than facet.range, which runs one query per year.

Elements matching `data-timebar-show-on-ready` lose their `hidden` attribute and their inline `display` once the time
bar has data.

### Custom Search Facets

`xslt/mir/solr/response/facets.xsl` extends the MIR facet list with facets that are not Solr facet fields, e.g. a time bar.
A custom facet is a template in mode `custom-facet` that matches `facet[@name='...']` and receives the Solr
response as parameter `response`. The stylesheet is registered as `facets` include:

```properties
MCR.URIResolver.xslIncludes.facets=%MCR.URIResolver.xslIncludes.facets%,my-facet.xsl
MIR.Response.Facet.Custom=%MIR.Response.Facet.Custom%,my.facet
```

```xslt
<xsl:template match="facet[@name='my.facet']" mode="custom-facet">
  <xsl:param name="response"/>
  <div class="card">...</div>
</xsl:template>
```

Custom facets listed in `MIR.Response.Facet.Custom.First` are rendered before the Solr facets, those listed in
`MIR.Response.Facet.Custom` after them, each in the order of the property. A facet listed in both is rendered first
only. The visibility properties apply to Solr facets and custom facets, all conditions must be met:

| Property                              | Description                                       |
|---------------------------------------|---------------------------------------------------|
| MIR.Response.Facet.{name}.Enabled     | `false` hides the facet                           |
| MIR.Response.Facet.{name}.Roles       | comma separated roles, empty means all            |

A single value of a Solr facet is hidden with `MIR.Response.Facet.{name}.Value.{value}.Roles`, comma separated roles,
empty means all. A facet without visible values is hidden. This only changes the display, the value can still be
filtered with a request parameter.

Projects with their own copy of `xslt/mir/solr/response/facets.xsl` hide this one and get neither custom facets nor
`.Value.{value}.Roles`.

### Date of Publication Time Bar

A ready-made custom facet shows the publication year as time bar. It uses the Solr field `mods.yearIssued` that MyCoRe
indexes from `mods:dateIssued`, so no indexing or Solr configuration is needed. To enable it, add the facet:

```properties
MCR.URIResolver.xslIncludes.facets=%MCR.URIResolver.xslIncludes.facets%,rep/solr/response/facets/timebar.xsl
MIR.Response.Facet.Custom=%MIR.Response.Facet.Custom%,mods.yearIssued
```

Use `MIR.Response.Facet.Custom.First` instead to show the time bar as first facet. The facet stays hidden until
the time bar has data. The label is the message key `rep.facet.dateIssued`. The bars use the CSS variable
`--timebar-color` of the `[data-timebar]` element, otherwise the background color of `.btn-secondary`.

### Refereed

Marks a publication as refereed (`yes`), not refereed (`no`) or explicitly undetermined (`undetermined`) in
`mods:extension[@type='characteristics']/chars/@refereed`. Without a value, it is undetermined as well. Set
`REP.Refereed.Inherit=true` to use the value of the nearest host or series instead, up to three levels up. An explicit
`undetermined` stops the inheritance. To enable it, add the indexing and the metadata box field `refereed`:

```properties
MCR.URIResolver.xslImports.solr-document=%MCR.URIResolver.xslImports.solr-document%,rep/solr/indexing/refereed.xsl
MCR.URIResolver.xslIncludes.metadatabox=%MCR.URIResolver.xslIncludes.metadatabox%,rep/object-page/boxes/metadata/refereed.xsl
MIR.MetadataBox.Fields=%MIR.MetadataBox.Fields%,refereed
```

The position of `refereed` in `MIR.MetadataBox.Fields` sets its position in the metadata box.

Place the field and the cleanup rule in the project's editor customization:

```xml
<xed:modify ref="admin.fields">
  <xed:include ref="rep.extension.refereed" before="related.item.search.of.all.items" />
</xed:modify>
<xed:modify ref="cleanup-rules">
  <xed:include ref="rep.refereed.cleanup-rules" />
</xed:modify>
```

The Solr field `mods.refereed` holds `yes`, `no` or `undetermined`. To show it as facet, add it to `facet.field` of the
`/find` request handler. Restrict values with the facet value visibility, e.g. only `yes` for guests and submitters:

```properties
MIR.Response.Facet.mods.refereed.Value.no.Roles=editor,admin
MIR.Response.Facet.mods.refereed.Value.undetermined.Roles=editor,admin
```

The metadata page shows the value to users with one of the roles in `REP.Refereed.Roles`, empty (default) means all
users including guests. Users with one of the roles in `REP.Refereed.Popover.Roles` (default `editor,admin`) also get
a popover with the values of the publication and its hosts and series, the value in use is bold. The popover shows
the genre of the classification `REP.Refereed.GenreClassId` (default `mir_genres`).

| Property                         | Default        | Description                                          |
|----------------------------------|----------------|------------------------------------------------------|
| REP.Refereed.Inherit             | `false`        | `true` uses the value of the nearest host or series  |
| REP.Refereed.Editor.Undetermined | `false`        | `true` offers `undetermined` as option in the editor |
| REP.Refereed.Roles               |                | roles that see the value, empty means all            |
| REP.Refereed.Popover.Roles       | `editor,admin` | roles that see the popover                           |
| REP.Refereed.GenreClassId        | `mir_genres`   | genre classification shown in the popover            |

Override these message keys to change the texts: `component.mods.metaData.dictionary.refereed` (label),
`rep.refereed.value.*` (value on the metadata page and in the popover), `mir.characteristics.yes` and `.no`,
`rep.editor.refereed.undetermined` (editor options), `rep.editor.refereed.help` (editor help) and
`mir.response.facet.mods.refereed.*` (facet). With inheritance, change `rep.editor.refereed.help`, because an empty
value is not undetermined then.

The Solr field is always defined by reposis_common, remove it from the project's schema. Do not keep an own indexing
of this field next to `rep/solr/indexing/refereed.xsl`: it is single-valued and indexing would fail. Remove a former
`mods.refereed.public` field and its facet configuration.

Reload the Solr configuration and rebuild the Solr metadata index afterwards.

### Editor Templates

`rep-editor-includes.xed` is added to `MIR.EditorForms.CustomIncludes` by default and provides templates that
projects can use in their editor customization:

| Template                     | Description                                                  |
|------------------------------|--------------------------------------------------------------|
| `rep.ddc.repeat`             | Dewey Decimal Classification (`DDC`), replaces `sdnb.repeat` |
| `rep.extension.refereed`     | Refereed field, see [Refereed](#refereed)                    |
| `rep.refereed.cleanup-rules` | Cleanup rule for the refereed field                          |

### GeoSearch

The GeoSearch is a component that show a map with all coordinates of the documents in this repository. 
The user can then search for documents in a specific area, with different shapes (circle, polygon).

| Property                              | Description                                                            |
|---------------------------------------|------------------------------------------------------------------------|
| MCR.GeoSearch.Solr.Map.CenterX        | The center of the map in X direction (longitude) for the initial view  |
| MCR.GeoSearch.Solr.Map.CenterY        | The center of the map in Y direction (latitude) for the initial view   |
| MCR.GeoSearch.Solr.Map.Zoom           | The zoom level for the initial view                                    |
| MCR.GeoSearch.Solr.Public.SearchURI   | The URI for the public search                                          |
| MCR.GeoSearch.Solr.Internal.SearchURI | The URI for the internal search                                        |
| MCR.GeoSearch.Solr.InternalRoles      | The roles that are allowed to see the internal search                  |
| MCR.GeoSearch.Solr.WKT.Field          | The field that will be used for the WKT search                         |

The properties contain sane defaults, so you only need to change them if you want to change the default behavior.

To enable the GeoSearch you need to add the link to the navigation.xml:
    
```xml
<item href="/vue/geo-search/" type="intern" replaceMenu="false" constrainPopUp="false">
    <label xml:lang="de">Geografischer Sucheinstieg</label>
    <label xml:lang="en">Geographic search entry</label>
</item>
```

### Metrics
The metrics implementation allows to load journal metrics from different providers. The metrics are stored  encrypted in the mods:extension section of the journal object.

To enable the implementation you have to set the following properties in mycore.properties:  

```properties
MCR.EventHandler.MCRObject.010.Class=de.gbv.reposis.metrics.MCRUpdateJournalMetricsEventHandler


MCR.Crypt.Cipher.jcr.class=org.mycore.crypt.MCRAESCipher
MCR.Crypt.Cipher.jcr.KeyFile=%MCR.datadir%/cipher/keyjcr.secret

MCR.Crypt.Cipher.jcr_intern.class=org.mycore.crypt.MCRAESCipher
MCR.Crypt.Cipher.jcr_intern.KeyFile=%MCR.datadir%/cipher/keyjcr.secret
MCR.Crypt.Cipher.jcr_intern.EnableACL=false
```

To generate the keys you have to run the following command:

```bash
generate keyfile for cipher jcr
```

#### Scopus
To use the Scopus metrics provider you have to set the following properties in mycore.properties:

```properties
MCR.MODS.Metrics.Provider.Scopus=de.gbv.reposis.metrics.scopus.MCRScopusMetricsProvider
MIR.Scopus.API.Key=YOUR_API_KEY
```


#### Web of Science
To use the Web of Science metrics provider you have to set the following properties in mycore.properties:

```properties
MCR.MODS.Metrics.Provider.WebOfScience=de.gbv.reposis.metrics.wos.MCRWOSMetricsProvider
MIR.WebOfScience.API.Key=YOUR_API_KEY
```

### Shibboleth

#### Realm Updater

The realm updater takes the dfn aai metadata and takes all the scopes and creates a realm for each scope.
The realm updater is configured in mycore.properties, e.g.:

```properties
MCR.Cronjob.Jobs.RealmFileUpdater=de.gbv.reposis.user.shibboleth.MCRSAMLEntitiesRealmFileUpdater
MCR.Cronjob.Jobs.RealmFileUpdater.Cron=0 4 * * *
#MCR.Cronjob.Jobs.RealmFileUpdater.Cron=* * * * *
MCR.Cronjob.Jobs.RealmFileUpdater.Url=https://www.aai.dfn.de/metadata/dfn-aai-idp-metadata.xml
MCR.Cronjob.Jobs.RealmFileUpdater.PreserveRealmsWithUsers=true
```

The cronjob uses the [mycore-cronjob implementation](https://www.mycore.de/documentation/basics/basics_cronjob/). It has the following properties:

| Property                                                  | Default                  | Description                                                                                  |
|-----------------------------------------------------------|--------------------------|----------------------------------------------------------------------------------------------|
| MCR.Cronjob.Jobs.RealmFileUpdater                         |                          | The Cronjob definition. Contains the class of the Implementation.                            |
| MCR.Cronjob.Jobs.RealmFileUpdater.Cron                    |                          | When does the cron job run.                                                                  |
| MCR.Cronjob.Jobs.RealmFileUpdater.Url                     |                          | The URL to the DFN Metadata, which will be converted.                                        |
| MCR.Cronjob.Jobs.RealmFileUpdater.PreserveRealmsWithUsers | true                     | If true Cronjob does not delete realms if there is a user in the db with the realm assigned. |
| MCR.Cronjob.Jobs.RealmFileUpdater.RealmsFilePath          | %MCR.datadir%/realms.xml | The path where the realms.xml can be found.                                                  |
| MCR.Cronjob.Jobs.RealmFileUpdater.FilterEntities          |                          | A comma separated list of entities that should be filtered.                                  |
| MCR.Cronjob.Jobs.RealmFileUpdater.PreserveRealms          | local,shibboleth         | A comma separated list of realms that should not be changed.                                 |

#### Shibboleth Login 2

The Shibboleth Login 2 is a new implementation of the Shibboleth Login. Its main difference to the old implementation is that it is more flexible regarding the attribute mapping and the user creation.
You need to add the Servlet to the web-fragment.xml:

```xml
  <servlet>
    <servlet-name>MCRShibbolethLoginServlet2</servlet-name>
    <servlet-class>de.gbv.reposis.user.shibboleth.MCRShibbolethLoginServlet2</servlet-class>
  </servlet>
  <servlet-mapping>
    <servlet-name>MCRShibbolethLoginServlet2</servlet-name>
    <url-pattern>/servlets/MCRShibbolethLoginServlet2</url-pattern>
  </servlet-mapping>
```

The configuration is done in mycore.properties:

```properties
MCR.User.Shibboleth.PersistUser=true
MCR.User.Shibboleth.Mapper=de.gbv.reposis.user.shibboleth.MCRDefaultConfigurableShibbolethUserMapper
MCR.User.Shibboleth.Merger=de.gbv.reposis.user.shibboleth.MCRDefaultConfigurableShibbolethUserMerger
MCR.User.Shibboleth.NewUserHandler=de.gbv.reposis.user.shibboleth.MCRDefaultConfigurableShibbolethNewUserHandler
```

| Property                                | Default                                                                       | Description                                                             |
|-----------------------------------------|-------------------------------------------------------------------------------|-------------------------------------------------------------------------|
| MCR.User.Shibboleth.PersistUser         | true                                                                          | If true the user will be persisted in the database when he logs in.     |
| MCR.User.Shibboleth.Mapper              | de.gbv.reposis.user.shibboleth.MCRDefaultConfigurableShibbolethUserMapper     | The class that maps the shibboleth attributes to the user object.       |
| MCR.User.Shibboleth.Mapper.DefaultRoles |                                                                               | A comma separated list of roles that will be assigned to the user .     |
| MCR.User.Shibboleth.Merger              | de.gbv.reposis.user.shibboleth.MCRDefaultConfigurableShibbolethUserMerger     | The class that merges the user object with the user object from the db. |
| MCR.User.Shibboleth.NewUserHandler      | de.gbv.reposis.user.shibboleth.MCRDefaultConfigurableShibbolethNewUserHandler | The class that handles the new user. Eg. send an email.                 |

The default mapper maps the following attributes:

| Shibboleth Attribute | User Attribute | 
|----------------------|----------------|
| displayName          | name           | 
| mail                 | email          | 

The user id is taken from the getRemoteUser() method of the request.

The default merger doesnt merge anything.

The default new user handler does nothing.

##### MCRConfigurableNewShibbolethUserMailer

The MCRConfigurableNewShibbolethUserMailer is a new user handler that sends an email to somebody when he logs in for the
first time.
The Mailer is configured in mycore.properties:

```properties
MCR.User.Shibboleth.NewUserHandler=de.gbv.reposis.user.shibboleth.MCRConfigurableNewShibbolethUserMailer
MCR.User.Shibboleth.NewUserHandler.MailTo=exampleReceiver@mail.com
MCR.User.Shibboleth.NewUserHandler.MailFrom=exampleSender@mail.com
MCR.User.Shibboleth.NewUserHandler.MailSubjectKey=shibboleth.newUser.mail.subject
MCR.User.Shibboleth.NewUserHandler.MailBodyKey=shibboleth.newUser.mail.body
MCR.User.Shibboleth.NewUserHandler.MailLocaleKey=de
MCR.User.Shibboleth.NewUserHandler.Bcc=false
```

| Property                                          | Default | Description                                                       |
|---------------------------------------------------|---------|-------------------------------------------------------------------|
| MCR.User.Shibboleth.NewUserHandler.MailTo         |         | The email address of the receiver. Can be a comma separated list. |
| MCR.User.Shibboleth.NewUserHandler.MailFrom       |         | The email address of the sender.                                  |
| MCR.User.Shibboleth.NewUserHandler.MailSubjectKey |         | The key which will be use to translate the subject.               |
| MCR.User.Shibboleth.NewUserHandler.MailBodyKey    |         | The key which will be use to translate the body.                  |
| MCR.User.Shibboleth.NewUserHandler.MailLocaleKey  |         | The locale which will be used for the translation                 |
| MCR.User.Shibboleth.NewUserHandler.Bcc            | true    | If true the receiver will be in the bcc field.                    |

The arguments for the translation are:

* {0} = the user id
* {1} = the label of the realm
* {2} = the email address of the user
* {3} = the name of the user

All classes are loaded with
the [configurable instace concept](https://www.mycore.de/documentation/basics/basics_configurable_instance/).

### Agreement Mailer

| Property                   | Description                                                                                                |
|----------------------------|------------------------------------------------------------------------------------------------------------|
| MCR.mir-module.MailSender  | The Mail Address from which the agreement will be sent                                                     |
| MCR.mir-module.EditorMail  | The Mail Address where the agreement will be sent to, if `MIR.Agreement.MailTo` is not set                 |
| MIR.Agreement.MailTo       | Optional. Mail Address where the agreement will be sent to, instead of `MCR.mir-module.EditorMail`         |
| MCR.Mail.Server            | The Mail Server which will be used to send the mail                                                        |
| MIR.Agreement.MailTemplate | The template which will be used for the Mail. Default Value: agreement_mail_template.xhtml                 |
| MIR.Agreement.File         | The file which will be attached to the mail. The file must be stored in the web folder `content/publish/`. |
| MIR.Agreement.File.URL     | Optional. Complete URL of the file which will be attached to the mail, instead of `MIR.Agreement.File`. Useful if the application can not reach its own web folder, e.g. because of a WAF. |

There is also an editor specific property and an event handler which needs to be set in the mycore.properties:
```properties
MIR.EditorForms.CustomIncludes=%MIR.EditorForms.CustomIncludes%,xslTransform:mir2xeditor:webapp:editor/editor-agreement-customization.xed
MCR.EventHandler.MCRObject.019j.Class=de.gbv.reposis.agreement.VZGMailAgreementEventHandler
```


The Mail template is a xhtml file which can be found in the reposis_common module.
The template has Variables which will be replaced with the actual values. The placeholders are Elements in the with the
Namespace `xmlns:plc="https://gbv.de/mail-placeholder"`.

The template has the following variables:

| Variable       | Description                                                                 |
|----------------|-----------------------------------------------------------------------------|
| `<plc:user />` | The name of the user                                                        |
| `<plc:link />` | The link to the accepted agreement                                          |


There are Message Properties which can be set in the message.properties file:

| Property                           | Description                                                                             | Default Value                                     |
|------------------------------------|-----------------------------------------------------------------------------------------|---------------------------------------------------|
| project.form.agreement.accept.pre  | The text which will be displayed before the link to the agreement in the editor         | Ich habe die                                      |
| project.form.agreement.accept.post | The text which will be displayed after the link to the agreement in the editor          | Einverständniserklärung                           |
| project.form.agreement.accept.link | The text which will be displayed as the link to the agreement in the editor             | gelesen und akzeptiere sie.                       |
| project.form.agreement             | The text which will be displayed as a legend for the agreement in the editor            | Einverständniserklärung                           |
| project.form.validation.agreement  | The text which will be displayed as a validation error if the agreement is not accepted | Sie müssen der Einverständniserklärung zustimmen. |

## Sitelinks

The Sitelinks servlet provides HTML sitelinks based on Solr and is optimized for **Google Scholar**.
It allows hierarchical navigation through publications, organized by year, using path parameters.
By default, the servlet is disabled but can be activated and configured as follows:

```
# Set to "false" to enable the servlet.
MCR.Servlet.SitelinksServlet.Disabled=true

# Configure the service and mapper for the Sitelinks servlet.
SitelinksServlet.Service.Class=de.gbv.reposis.sitelinks.SitelinksService
SitelinksServlet.Service.MetadataService.Class=de.gbv.reposis.sitelinks.SitelinksSolrMetadataService
SitelinksServlet.Service.MetadataService.FilterQuery=worldReadable:true AND ((objectType:mods AND -state:*) OR (objectType:mods AND state:published))
SitelinksServlet.Mapper.Class=de.gbv.reposis.sitelinks.SitelinksXslPageMapper

# Number of objects displayed per page in the sitelinks pagination.
Sitelinks.PageSize=100
```

The entry page is located at `/sitelinks` and may need to be allowed in the `robots.txt` file.

## LDAPLoginServlet

The LDAPLoginServlet can be used to enable login via LDAP. By default, the servlet is disabled.
To set it up, an LDAP DN resolver and an LDAP client must be configured, and, if necessary, mappers for the user
attributes can be defined.
The DN resolver determines the distinguished name (DN) used to authenticate a user by their username (e.g. by template
or LDAP search).
Additionally, a default role can be assigned to all LDAP users.

```
# Set to "false" to enable the servlet.
MCR.Servlet.LDAPLoginServlet.Disabled=false

# Define persistence strategy
MCRLDAPLoginServlet.PersistenceStrategy.test.Class=de.gbv.reposis.user.persistence.MCRUserUpdateIfExistsStrategy
MCRLDAPLoginServlet.PersistenceStrategy.test.UpdateStrategy.Class=de.gbv.reposis.user.persistence.MCRUserUpdateMergeStrategy
MCRLDAPLoginServlet.PersistenceStrategy.test.UpdateStrategy.UserMerger.Class=de.gbv.reposis.user.merger.MCRUserAttributeGapFillMerger

# Configure the auth service service.
MCRLDAPLoginServlet.AuthService.test.Class=de.gbv.reposis.user.ldap.MCRLDAPAuthService
# Always map the default role.
#MCRLDAPLoginServlet.AuthService.test.DefaultRoles=submitter
# If no role is mapped, the fallback is used
#MCRLDAPLoginServlet.AuthService.test.FallbackRoles=submitter

# Configure the ldap dn resolver as static template resolver
MCRLDAPLoginServlet.AuthService.test.Resolver.Class=de.gbv.reposis.user.ldap.dn.MCRLDAPTemplateDNResolver
MCRLDAPLoginServlet.AuthService.test.Resolver.BaseDN=ou=people,dc=example,dc=org
MCRLDAPLoginServlet.AuthService.test.Resolver.AttributeName=uid

# Alternatively, configure the ldap dn resolver as a search-based resolver,
# which looks up the DN via an LDAP search instead of building it from a template.
# Useful when usernames are not directly part of the DN (e.g. multiple OUs, custom RDN attributes).
#MCRLDAPLoginServlet.AuthService.test.Resolver.Class=de.gbv.reposis.user.ldap.dn.MCRLDAPSearchDNResolver
#MCRLDAPLoginServlet.AuthService.test.Resolver.BaseDN=ou=people,dc=example,dc=org
#MCRLDAPLoginServlet.AuthService.test.Resolver.SearchFilter=(uid={0})
#MCRLDAPLoginServlet.AuthService.test.Resolver.ConnectionSettings.Class=de.gbv.reposis.user.ldap.MCRLDAPConnectionSettings
#MCRLDAPLoginServlet.AuthService.test.Resolver.ConnectionSettings.ProviderUrl=ldap://xxxxx
#MCRLDAPLoginServlet.AuthService.test.Resolver.ConnectionSettings.Protocol=plain
# Optionally configure a service account for the search; if omitted, the search is anonymous.
#MCRLDAPLoginServlet.AuthService.test.Resolver.BindDN=cn=service,dc=example,dc=org
#MCRLDAPLoginServlet.AuthService.test.Resolver.BindPassword=xxxxx

# Configure the ldap client.
MCRLDAPLoginServlet.AuthService.test.Client.Class=de.gbv.reposis.user.ldap.MCRLDAPAuthClient
MCRLDAPLoginServlet.AuthService.test.Client.ConnectionSettings.Class=de.gbv.reposis.user.ldap.MCRLDAPConnectionSettings
MCRLDAPLoginServlet.AuthService.test.Client.ConnectionSettings.ProviderUrl=ldap://xxxxx
# Set protocol: plain|ssl
MCRLDAPLoginServlet.AuthService.test.Client.ConnectionSettings.Protocol=plain
# Optionally set custom connection timeout in milliseconds (default: 5000)
#MCRLDAPLoginServlet.AuthService.test.Client.ConnectionSettings.ConnectTimeout=5000
# Optionally set custom read timeout in milliseconds (default: 5000)
#MCRLDAPLoginServlet.AuthService.test.Client.ConnectionSettings.ReadTimeout=5000

# Configure the user mapper, combining attribute and role mapping.
#MCRLDAPLoginServlet.AuthService.test.UserMapper.Class=de.gbv.reposis.user.mapper.MCRUserMapper

# Configure the attribute mappings.
#MCRLDAPLoginServlet.AuthService.test.UserMapper.AttributeMapper.Class=de.gbv.reposis.user.mapper.attribute.MCRUserAttributeMapper
#MCRLDAPLoginServlet.AuthService.test.UserMapper.AttributeMapper.Attributes.1.Class=de.gbv.reposis.user.mapper.attribute.MCRConfigurableUserAttributePipelineMapping
#MCRLDAPLoginServlet.AuthService.test.UserMapper.AttributeMapper.Attributes.1.Source=displayName
#MCRLDAPLoginServlet.AuthService.test.UserMapper.AttributeMapper.Attributes.1.Target=realName
#MCRLDAPLoginServlet.AuthService.test.UserMapper.AttributeMapper.Attributes.2.Class=de.gbv.reposis.user.mapper.attribute.MCRConfigurableUserAttributePipelineMapping
#MCRLDAPLoginServlet.AuthService.test.UserMapper.AttributeMapper.Attributes.2.Source=mail
#MCRLDAPLoginServlet.AuthService.test.UserMapper.AttributeMapper.Attributes.2.Target=eMail

# Configure the role mappings.
#MCRLDAPLoginServlet.AuthService.test.UserMapper.RoleMapper.Class=de.gbv.reposis.user.mapper.role.MCRRoleMapper
# If the foo attribute equals bar, map the baz role
#MCRLDAPLoginServlet.AuthService.test.UserMapper.RoleMapper.Roles.1.Class=de.gbv.reposis.user.mapper.role.MCRConfigurableRolePipelineMapping
#MCRLDAPLoginServlet.AuthService.test.UserMapper.RoleMapper.Roles.1.Source=foo
#MCRLDAPLoginServlet.AuthService.test.UserMapper.RoleMapper.Roles.1.Matcher.Class=de.gbv.reposis.mapper.matcher.MCRStringEqualsMatcher
#MCRLDAPLoginServlet.AuthService.test.UserMapper.RoleMapper.Roles.1.Matcher.Value=bar
#MCRLDAPLoginServlet.AuthService.test.UserMapper.RoleMapper.Roles.1.PostProcessor.Class=de.gbv.reposis.mapper.postprocessor.MCRStringFixedValuePostProcessor
#MCRLDAPLoginServlet.AuthService.test.UserMapper.RoleMapper.Roles.1.PostProcessor.Value=baz
```

### realms.xml

For login, the servlet can be enabled via realms.xml
(for more information, see https://www.mycore.de/documentation/permissions/user_external_ldap/).
It can then look like this:

```xml
  <realm id="test">
    <label xml:lang="de">LDAP-Login</label>
    <label xml:lang="en">LDAP Login</label>
    <login url="LDAPLoginServlet?action=login" redirectParameter="url" realmParameter="realm">
      <label xml:lang="de">Login mit dem LDAP-Account</label>
      <label xml:lang="en">Login using LDAP account</label>
      <info>
        <label xml:lang="de">Hier können sie sich mit ihrem LDAP-Account anmelden.</label>
        <label xml:lang="en">You can log in using your LDAP account.</label>
      </info>
    </login>
  </realm>
```

## Frontend

### Error Page

The stylesheet `xslt/rep/layout/error.xsl` replaces the MIR error page (`MCR.ContentTransformer.mcr_error.Stylesheet`) and
customizes the contact email addresses.
For 401 and 403 errors it distinguishes by login state rather than by status code, since servlets usually respond
with 403 even for guests: guests get a login link, logged-in users a "permission denied" message.
Further error-page-specific templates can be integrated using the `xslInclude:ErrorPage` hook.  
The email addresses can be configured via the following properties: `REP.ErrorPage.Mail.General` and
`REP.ErrorPage.Mail.Technical`.

### Codemeta

#### Metadata

Codemeta metadata view and export can be enabled via mycore.properties:

```properties
# Enable CodeMeta metadata display
MCR.URIResolver.xslImports.modsmeta=%MCR.URIResolver.xslImports.modsmeta%,rep/object-page/boxes/codemeta.xsl
MIR.Layout.Start=%MIR.Layout.Start%,rep-codemeta-metadata
# Enable CodeMeta metadata export
MCR.ContentTransformer.mods2codemeta-jsonld.Stylesheet=xslt/rep/codemeta/mycoreobject2jsonld.xsl
MCR.ContentTransformer.mods2codemeta-jsonld.TransformerFactoryClass=net.sf.saxon.TransformerFactoryImpl
MCR.Export.Transformers=%MCR.Export.Transformers%,mods2codemeta-jsonld:CodeMeta
```

#### OAI

OAI Codemeta set can be enabled via mycore.properties:

```properties
MCR.ContentTransformer.oai-codemeta.Stylesheet=xslt/rep/codemeta/mycoreobject2jsonld.xsl,xslt/rep/codemeta/jsonld2rdf.xsl
MCR.ContentTransformer.oai-codemeta.TransformerFactoryClass=net.sf.saxon.TransformerFactoryImpl
MCR.OAIDataProvider.MetadataFormat.codemeta.Schema=http://www.openarchives.org/OAI/2.0/rdf.xsd
MCR.OAIDataProvider.MetadataFormat.codemeta.Namespace=http://www.w3.org/1999/02/22-rdf-syntax-ns#
MCR.OAIDataProvider.OAI2.Sets.codemeta.URI=webapp:oai/set_codemeta.xml
MCR.OAIDataProvider.OAI2.Sets.codemeta.Query=mods.genre:software
```

## Resolver Commands

The following commands are available in the CLI and the WebCLI of every application using reposis-common. They only
read data and print the results to the log.

| Command | Description |
|---------|-------------|
| `show uri {uri}` | Resolves the URI and prints the resulting XML, e.g. `show uri mcrobject:mir_mods_00000001` |
| `test enrichment data source {source} with {type} {value}` | Resolves the identifier with a single enrichment data source, e.g. `test enrichment data source DataCite with doi 10.5281/zenodo.1234`. Prints the URI built from `MCR.MODS.EnrichmentResolver.DataSource.{source}.{type}.URI`, the unfiltered result and whether the enricher uses it or why it ignores it (resolving failed, no `mods:mods`, empty or invalid MODS). |
| `test enrichment configuration {config} with {type} {value}` | Enriches a publication that only has the given identifier with the enrichment configuration `MCR.MODS.EnrichmentResolver.DataSources.{config}`, e.g. `test enrichment configuration import with doi 10.5281/zenodo.1234`. Prints every step (data source results and the publication after each merge) and the enriched publication. |

## Development

You can add these to your ~/.mycore/(dev-)mir/.mycore.properties

```
MCR.Developer.Resource.Override=/path/to/reposis_common/src/main/resources
MCR.LayoutService.LastModifiedCheckPeriod=0
MCR.UseXSLTemplateCache=false
MCR.SASS.DeveloperMode=true
```
