/*
 * Copyright 1999-2024 Alibaba Group Holding Ltd.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

/*
 * Nacos 2.3.2 schema for GaussDB (PostgreSQL protocol, gsjdbc4.jar).
 *
 * Applicable to: GaussDB V2.0-10.0.0, kernel 507.0.0 (PostgreSQL compatibility mode).
 *
 * IMPORTANT: create the database with DBCOMPATIBILITY='PG' if possible.
 * In Oracle compatibility mode (A), an empty string is treated as NULL, and the
 * Nacos queries that use tenant_id = '' will not behave as expected.
 *
 *   CREATE DATABASE nacos DBCOMPATIBILITY = 'PG' ENCODING = 'UTF8';
 */

/******************************************/
/*   table name = config_info              */
/******************************************/
CREATE TABLE config_info (
  id              BIGSERIAL       NOT NULL,
  data_id         VARCHAR(255)    NOT NULL,
  group_id        VARCHAR(128),
  content         TEXT            NOT NULL,
  md5             VARCHAR(32),
  gmt_create      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  src_user        TEXT,
  src_ip          VARCHAR(50),
  app_name        VARCHAR(128),
  tenant_id       VARCHAR(128)    DEFAULT '',
  c_desc          VARCHAR(256),
  c_use           VARCHAR(64),
  effect          VARCHAR(64),
  type            VARCHAR(64),
  c_schema        TEXT,
  encrypted_data_key TEXT         NOT NULL,
  CONSTRAINT pk_config_info PRIMARY KEY (id),
  CONSTRAINT uk_configinfo_datagrouptenant UNIQUE (data_id, group_id, tenant_id)
);
COMMENT ON TABLE config_info IS 'config_info';

/******************************************/
/*   table name = config_info_aggr         */
/******************************************/
CREATE TABLE config_info_aggr (
  id              BIGSERIAL       NOT NULL,
  data_id         VARCHAR(255)    NOT NULL,
  group_id        VARCHAR(128)    NOT NULL,
  datum_id        VARCHAR(255)    NOT NULL,
  content         TEXT            NOT NULL,
  gmt_modified    TIMESTAMP       NOT NULL,
  app_name        VARCHAR(128),
  tenant_id       VARCHAR(128)    DEFAULT '',
  CONSTRAINT pk_config_info_aggr PRIMARY KEY (id),
  CONSTRAINT uk_configinfoaggr_datagrouptenantdatum UNIQUE (data_id, group_id, tenant_id, datum_id)
);

/******************************************/
/*   table name = config_info_beta         */
/******************************************/
CREATE TABLE config_info_beta (
  id              BIGSERIAL       NOT NULL,
  data_id         VARCHAR(255)    NOT NULL,
  group_id        VARCHAR(128)    NOT NULL,
  app_name        VARCHAR(128),
  content         TEXT            NOT NULL,
  beta_ips        VARCHAR(1024),
  md5             VARCHAR(32),
  gmt_create      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  src_user        TEXT,
  src_ip          VARCHAR(50),
  tenant_id       VARCHAR(128)    DEFAULT '',
  encrypted_data_key TEXT         NOT NULL,
  CONSTRAINT pk_config_info_beta PRIMARY KEY (id),
  CONSTRAINT uk_configinfobeta_datagrouptenant UNIQUE (data_id, group_id, tenant_id)
);

/******************************************/
/*   table name = config_info_tag          */
/******************************************/
CREATE TABLE config_info_tag (
  id              BIGSERIAL       NOT NULL,
  data_id         VARCHAR(255)    NOT NULL,
  group_id        VARCHAR(128)    NOT NULL,
  tenant_id       VARCHAR(128)    DEFAULT '',
  tag_id          VARCHAR(128)    NOT NULL,
  app_name        VARCHAR(128),
  content         TEXT            NOT NULL,
  md5             VARCHAR(32),
  gmt_create      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  src_user        TEXT,
  src_ip          VARCHAR(50),
  CONSTRAINT pk_config_info_tag PRIMARY KEY (id),
  CONSTRAINT uk_configinfotag_datagrouptenanttag UNIQUE (data_id, group_id, tenant_id, tag_id)
);

/******************************************/
/*   table name = config_tags_relation     */
/******************************************/
CREATE TABLE config_tags_relation (
  id              BIGINT          NOT NULL,
  tag_name        VARCHAR(128)    NOT NULL,
  tag_type        VARCHAR(64),
  data_id         VARCHAR(255)    NOT NULL,
  group_id        VARCHAR(128)    NOT NULL,
  tenant_id       VARCHAR(128)    DEFAULT '',
  nid             BIGSERIAL       NOT NULL,
  CONSTRAINT pk_config_tags_relation PRIMARY KEY (nid),
  CONSTRAINT uk_configtagrelation_configidtag UNIQUE (id, tag_name, tag_type)
);
CREATE INDEX idx_tenant_id ON config_tags_relation (tenant_id);

/******************************************/
/*   table name = group_capacity           */
/******************************************/
CREATE TABLE group_capacity (
  id              BIGSERIAL       NOT NULL,
  group_id        VARCHAR(128)    NOT NULL DEFAULT '',
  quota           INTEGER         NOT NULL DEFAULT 0,
  "usage"         INTEGER         NOT NULL DEFAULT 0,
  max_size        INTEGER         NOT NULL DEFAULT 0,
  max_aggr_count  INTEGER         NOT NULL DEFAULT 0,
  max_aggr_size   INTEGER         NOT NULL DEFAULT 0,
  max_history_count INTEGER        NOT NULL DEFAULT 0,
  gmt_create      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_group_capacity PRIMARY KEY (id),
  CONSTRAINT uk_group_id UNIQUE (group_id)
);

/******************************************/
/*   table name = his_config_info          */
/******************************************/
CREATE TABLE his_config_info (
  id              BIGINT          NOT NULL,
  nid             BIGSERIAL       NOT NULL,
  data_id         VARCHAR(255)    NOT NULL,
  group_id        VARCHAR(128)    NOT NULL,
  app_name        VARCHAR(128),
  content         TEXT            NOT NULL,
  md5             VARCHAR(32),
  gmt_create      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  src_user        TEXT,
  src_ip          VARCHAR(50),
  op_type         CHAR(10),
  tenant_id       VARCHAR(128)    DEFAULT '',
  encrypted_data_key TEXT         NOT NULL,
  CONSTRAINT pk_his_config_info PRIMARY KEY (nid)
);
CREATE INDEX idx_his_gmt_create ON his_config_info (gmt_create);
CREATE INDEX idx_his_gmt_modified ON his_config_info (gmt_modified);
CREATE INDEX idx_his_did ON his_config_info (data_id);

/******************************************/
/*   table name = tenant_capacity          */
/******************************************/
CREATE TABLE tenant_capacity (
  id              BIGSERIAL       NOT NULL,
  tenant_id       VARCHAR(128)    NOT NULL DEFAULT '',
  quota           INTEGER         NOT NULL DEFAULT 0,
  "usage"         INTEGER         NOT NULL DEFAULT 0,
  max_size        INTEGER         NOT NULL DEFAULT 0,
  max_aggr_count  INTEGER         NOT NULL DEFAULT 0,
  max_aggr_size   INTEGER         NOT NULL DEFAULT 0,
  max_history_count INTEGER        NOT NULL DEFAULT 0,
  gmt_create      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_tenant_capacity PRIMARY KEY (id),
  CONSTRAINT uk_tenant_id UNIQUE (tenant_id)
);

/******************************************/
/*   table name = tenant_info              */
/******************************************/
CREATE TABLE tenant_info (
  id              BIGSERIAL       NOT NULL,
  kp              VARCHAR(128)    NOT NULL,
  tenant_id       VARCHAR(128)    DEFAULT '',
  tenant_name     VARCHAR(128)    DEFAULT '',
  tenant_desc     VARCHAR(256),
  create_source   VARCHAR(32),
  gmt_create      BIGINT          NOT NULL,
  gmt_modified    BIGINT          NOT NULL,
  CONSTRAINT pk_tenant_info PRIMARY KEY (id),
  CONSTRAINT uk_tenant_info_kptenantid UNIQUE (kp, tenant_id)
);
CREATE INDEX idx_tenant_info_tenant_id ON tenant_info (tenant_id);

/******************************************/
/*   auth tables                           */
/******************************************/
CREATE TABLE users (
  username        VARCHAR(50)     NOT NULL,
  password        VARCHAR(500)    NOT NULL,
  enabled         BOOLEAN         NOT NULL,
  CONSTRAINT pk_users PRIMARY KEY (username)
);

CREATE TABLE roles (
  username        VARCHAR(50)     NOT NULL,
  role            VARCHAR(50)     NOT NULL,
  CONSTRAINT uk_user_role UNIQUE (username, role)
);

CREATE TABLE permissions (
  role            VARCHAR(50)     NOT NULL,
  resource        VARCHAR(128)    NOT NULL,
  action          VARCHAR(8)      NOT NULL,
  CONSTRAINT uk_role_permission UNIQUE (role, resource, action)
);

INSERT INTO users (username, password, enabled)
VALUES ('nacos', '$2a$10$EuWPZHzz32dJN7jexM34MOeYirDdFAZm2kuWj7VEOJhhZkDrxfvUu', TRUE);

INSERT INTO roles (username, role) VALUES ('nacos', 'ROLE_ADMIN');
