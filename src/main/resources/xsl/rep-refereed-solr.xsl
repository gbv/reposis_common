<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
  xmlns:exslt="http://exslt.org/common"
  xmlns:mods="http://www.loc.gov/mods/v3"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="exslt mods">

  <xsl:import href="xslImport:solr-document:rep-refereed-solr.xsl" />
  <xsl:include href="resource:xsl/rep-refereed.xsl" />

  <xsl:template match="mycoreobject[contains(@ID,'_mods_')]">
    <xsl:apply-imports />
    <xsl:variable name="refereed-result">
      <xsl:call-template name="get-refereed">
        <xsl:with-param name="mods" select="metadata/def.modsContainer/modsContainer/mods:mods" />
      </xsl:call-template>
    </xsl:variable>
    <field name="mods.refereed">
      <xsl:value-of select="exslt:node-set($refereed-result)/refereed/@value" />
    </field>
  </xsl:template>

</xsl:stylesheet>
