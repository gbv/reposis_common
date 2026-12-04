<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
  xmlns:mods="http://www.loc.gov/mods/v3"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="mods">

  <xsl:import href="xslImport:solr-document:rep-refereed-solr.xsl" />
  <xsl:include href="resource:xsl/rep-refereed.xsl" />

  <xsl:template match="mycoreobject[contains(@ID,'_mods_')]">
    <xsl:apply-imports />
    <field name="mods.refereed">
      <xsl:call-template name="get-refereed">
        <xsl:with-param name="mods" select="metadata/def.modsContainer/modsContainer/mods:mods" />
      </xsl:call-template>
    </field>
  </xsl:template>

</xsl:stylesheet>
