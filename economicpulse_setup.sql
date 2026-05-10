-- =============================================
-- STEP 1: CREATE DATABASE
-- =============================================
DROP DATABASE IF EXISTS economicpulse;
CREATE DATABASE economicpulse;
USE economicpulse;

-- =============================================
-- STEP 2: CREATE ALL 15 TABLES
-- =============================================

CREATE TABLE REGION (
    REGIONID      INT           PRIMARY KEY AUTO_INCREMENT,
    REGIONNAME    VARCHAR(100)  NOT NULL,
    STATECODE     CHAR(2)       NOT NULL,
    FIPSCODE      CHAR(5)       NOT NULL,
    POPULATION    INT           NOT NULL
);

CREATE TABLE METROPOLITAN_AREA (
    REGIONID            INT           PRIMARY KEY,
    METROAREACODE       VARCHAR(20)   NOT NULL,
    PRIMARYCITY         VARCHAR(100)  NOT NULL,
    MSACLASSIFICATION   VARCHAR(50)   NOT NULL,
    FOREIGN KEY (REGIONID) REFERENCES REGION(REGIONID)
);

CREATE TABLE COUNTY (
    REGIONID            INT           PRIMARY KEY,
    COUNTYFIPS          CHAR(5)       NOT NULL,
    COUNTYSEAT          VARCHAR(100)  NOT NULL,
    COUNTYPOPULATION    INT           NOT NULL,
    FOREIGN KEY (REGIONID) REFERENCES REGION(REGIONID)
);

CREATE TABLE STATE (
    REGIONID        INT           PRIMARY KEY,
    STATEABBREV     CHAR(2)       NOT NULL,
    GOVERNORNAME    VARCHAR(100)  NULL,
    CAPITALCITY     VARCHAR(100)  NOT NULL,
    FOREIGN KEY (REGIONID) REFERENCES REGION(REGIONID)
);

CREATE TABLE ECONOMIC_INDICATOR (
    INDICATORID         INT           PRIMARY KEY AUTO_INCREMENT,
    INDICATORNAME       VARCHAR(100)  NOT NULL,
    MEASUREMENTUNIT     VARCHAR(50)   NOT NULL,
    FREQUENCY           VARCHAR(20)   NOT NULL,
    CATEGORY            VARCHAR(50)   NOT NULL,
    SOURCEAPI           VARCHAR(200)  NULL
);

CREATE TABLE GDP_INDICATOR (
    INDICATORID     INT           PRIMARY KEY,
    GDPCOMPONENT    VARCHAR(100)  NOT NULL,
    BASEYEAR        INT           NOT NULL,
    FOREIGN KEY (INDICATORID) REFERENCES ECONOMIC_INDICATOR(INDICATORID)
);

CREATE TABLE EMPLOYMENT_INDICATOR (
    INDICATORID         INT           PRIMARY KEY,
    NAICSSECTORCODE     VARCHAR(20)   NOT NULL,
    EMPLOYMENTTYPE      VARCHAR(50)   NOT NULL,
    FOREIGN KEY (INDICATORID) REFERENCES ECONOMIC_INDICATOR(INDICATORID)
);

CREATE TABLE HOUSING_INDICATOR (
    INDICATORID     INT           PRIMARY KEY,
    HOUSINGTYPE     VARCHAR(50)   NOT NULL,
    PRICETIER       VARCHAR(50)   NOT NULL,
    FOREIGN KEY (INDICATORID) REFERENCES ECONOMIC_INDICATOR(INDICATORID)
);

CREATE TABLE TIME_SERIES_OBSERVATION (
    OBSERVATIONID           INT             PRIMARY KEY AUTO_INCREMENT,
    OBSERVATIONDATE         DATE            NOT NULL,
    VALUE                   DECIMAL(15,4)   NOT NULL,
    ISSEASONALLYADJUSTED    TINYINT(1)      NOT NULL,
    REVISIONNUMBER          INT             NOT NULL DEFAULT 0,
    REGIONID                INT             NOT NULL,
    INDICATORID             INT             NOT NULL,
    FOREIGN KEY (REGIONID)    REFERENCES REGION(REGIONID),
    FOREIGN KEY (INDICATORID) REFERENCES ECONOMIC_INDICATOR(INDICATORID)
);

CREATE TABLE INDUSTRY (
    INDUSTRYID          INT           PRIMARY KEY AUTO_INCREMENT,
    INDUSTRYNAME        VARCHAR(100)  NOT NULL,
    NAICSCODE           VARCHAR(10)   NOT NULL,
    NAICSLEVEL          INT           NOT NULL,
    PARENTINDUSTRYID    INT           NULL,
    FOREIGN KEY (PARENTINDUSTRYID) REFERENCES INDUSTRY(INDUSTRYID)
);

CREATE TABLE DOCUMENT (
    DOCUMENTID          INT           PRIMARY KEY AUTO_INCREMENT,
    TITLE               VARCHAR(200)  NOT NULL,
    PUBLICATIONDATE     DATE          NOT NULL,
    SENTIMENTSCORE      DECIMAL(5,4)  NULL,
    DOCTYPE             VARCHAR(50)   NOT NULL
);

CREATE TABLE DOCUMENT_REGION (
    DOCUMENTID  INT   NOT NULL,
    REGIONID    INT   NOT NULL,
    PRIMARY KEY (DOCUMENTID, REGIONID),
    FOREIGN KEY (DOCUMENTID) REFERENCES DOCUMENT(DOCUMENTID),
    FOREIGN KEY (REGIONID)   REFERENCES REGION(REGIONID)
);

CREATE TABLE USER (
    USERID          INT           PRIMARY KEY AUTO_INCREMENT,
    NAME            VARCHAR(100)  NOT NULL,
    EMAIL           VARCHAR(150)  NOT NULL,
    ROLE            VARCHAR(50)   NOT NULL,
    ORGANIZATION    VARCHAR(100)  NULL
);

CREATE TABLE ANALYTICS_TARGET (
    TARGETID        INT           PRIMARY KEY AUTO_INCREMENT,
    TARGETTYPE      VARCHAR(20)   NOT NULL,
    DESCRIPTION     VARCHAR(200)  NULL,
    REGIONID        INT           NULL,
    INDUSTRYID      INT           NULL,
    FOREIGN KEY (REGIONID)   REFERENCES REGION(REGIONID),
    FOREIGN KEY (INDUSTRYID) REFERENCES INDUSTRY(INDUSTRYID),
    CONSTRAINT chk_union CHECK (
        (REGIONID IS NOT NULL AND INDUSTRYID IS NULL)
        OR
        (REGIONID IS NULL AND INDUSTRYID IS NOT NULL)
    )
);

CREATE TABLE USER_QUERY (
    QUERYID             INT           PRIMARY KEY AUTO_INCREMENT,
    QUERYDATE           DATE          NOT NULL,
    QUERYTYPE           VARCHAR(50)   NOT NULL,
    DATERANGESTART      DATE          NOT NULL,
    DATERANGEEND        DATE          NOT NULL,
    USERID              INT           NOT NULL,
    TARGETID            INT           NOT NULL,
    FOREIGN KEY (USERID)   REFERENCES USER(USERID),
    FOREIGN KEY (TARGETID) REFERENCES ANALYTICS_TARGET(TARGETID)
);

-- =============================================
-- STEP 3: INSERT ALL DATA
-- =============================================

INSERT INTO REGION (REGIONNAME, STATECODE, FIPSCODE, POPULATION) VALUES
('New York Metro', 'NY', '36061', 8336817),
('Los Angeles Metro', 'CA', '06037', 3979576),
('Suffolk County', 'NY', '36103', 1525920),
('Cook County', 'IL', '17031', 5150233),
('Texas State', 'TX', '48000', 29145505),
('California State', 'CA', '06000', 39538223),
('Chicago Metro', 'IL', '17031', 2696555),
('Harris County', 'TX', '48201', 4713325),
('Boston Metro', 'MA', '25025', 692600),
('Middlesex County', 'MA', '25017', 1611699);

INSERT INTO METROPOLITAN_AREA (REGIONID, METROAREACODE, PRIMARYCITY, MSACLASSIFICATION) VALUES
(1, 'NYC-001', 'New York City', 'Metropolitan'),
(2, 'LA-001', 'Los Angeles', 'Metropolitan'),
(7, 'CHI-001', 'Chicago', 'Metropolitan'),
(9, 'BOS-001', 'Boston', 'Metropolitan');

INSERT INTO COUNTY (REGIONID, COUNTYFIPS, COUNTYSEAT, COUNTYPOPULATION) VALUES
(3, '36103', 'Riverhead', 1525920),
(4, '17031', 'Chicago', 5150233),
(8, '48201', 'Houston', 4713325),
(10, '25017', 'Cambridge', 1611699);

INSERT INTO STATE (REGIONID, STATEABBREV, GOVERNORNAME, CAPITALCITY) VALUES
(5, 'TX', 'Greg Abbott', 'Austin'),
(6, 'CA', 'Gavin Newsom', 'Sacramento');

INSERT INTO ECONOMIC_INDICATOR (INDICATORNAME, MEASUREMENTUNIT, FREQUENCY, CATEGORY, SOURCEAPI) VALUES
('Gross Domestic Product', 'Billions USD', 'quarterly', 'gdp', 'https://api.bea.gov'),
('Real GDP Growth Rate', 'Percent', 'quarterly', 'gdp', 'https://api.bea.gov'),
('GDP per Capita', 'USD', 'annual', 'gdp', 'https://api.bea.gov'),
('Unemployment Rate', 'Percent', 'monthly', 'employment', 'https://api.bls.gov'),
('Total Nonfarm Payrolls', 'Thousands', 'monthly', 'employment', 'https://api.bls.gov'),
('Labor Force Participation', 'Percent', 'monthly', 'employment', 'https://api.bls.gov'),
('Average Hourly Wages', 'USD', 'monthly', 'employment', 'https://api.bls.gov'),
('Housing Price Index', 'Index', 'monthly', 'housing', 'https://fred.stlouisfed.org'),
('Median Home Price', 'USD', 'monthly', 'housing', 'https://fred.stlouisfed.org'),
('Housing Starts', 'Thousands', 'monthly', 'housing', 'https://fred.stlouisfed.org'),
('Consumer Price Index', 'Index', 'monthly', 'gdp', 'https://api.bls.gov'),
('Federal Funds Rate', 'Percent', 'monthly', 'gdp', 'https://fred.stlouisfed.org');

INSERT INTO GDP_INDICATOR (INDICATORID, GDPCOMPONENT, BASEYEAR) VALUES
(1, 'Total Output', 2012),
(2, 'Growth Rate', 2012),
(3, 'Per Capita Output', 2012),
(11, 'Price Level', 1984),
(12, 'Monetary Policy Rate', 2000);

INSERT INTO EMPLOYMENT_INDICATOR (INDICATORID, NAICSSECTORCODE, EMPLOYMENTTYPE) VALUES
(4, '00-0000', 'full-time'),
(5, '00-0000', 'full-time'),
(6, '00-0000', 'full-time'),
(7, '00-0000', 'full-time');

INSERT INTO HOUSING_INDICATOR (INDICATORID, HOUSINGTYPE, PRICETIER) VALUES
(8, 'single-family', 'mid'),
(9, 'single-family', 'mid'),
(10, 'multi-family', 'low');

INSERT INTO INDUSTRY (INDUSTRYNAME, NAICSCODE, NAICSLEVEL, PARENTINDUSTRYID) VALUES
('Manufacturing', '31-33', 2, NULL),
('Finance and Insurance', '52', 2, NULL),
('Information Technology', '51', 2, NULL),
('Healthcare', '62', 2, NULL),
('Retail Trade', '44-45', 2, NULL),
('Motor Vehicle Manufacturing', '3361', 4, 1),
('Commercial Banking', '5221', 4, 2),
('Software Publishing', '5112', 4, 3),
('General Medical Hospitals', '6221', 4, 4),
('Grocery Stores', '4451', 4, 5);

INSERT INTO TIME_SERIES_OBSERVATION
(OBSERVATIONDATE, VALUE, ISSEASONALLYADJUSTED, REVISIONNUMBER, REGIONID, INDICATORID) VALUES
('2024-01-01', 25462.70, 1, 0, 1, 1),
('2024-04-01', 25843.20, 1, 0, 1, 1),
('2024-07-01', 26123.80, 1, 0, 1, 1),
('2024-01-01', 3.70, 1, 0, 1, 4),
('2024-02-01', 3.90, 1, 0, 1, 4),
('2024-03-01', 3.80, 1, 0, 1, 4),
('2024-01-01', 892450.00, 1, 0, 2, 9),
('2024-02-01', 895230.00, 1, 0, 2, 9),
('2024-03-01', 901100.00, 1, 0, 2, 9),
('2024-01-01', 4.10, 1, 0, 2, 4),
('2024-02-01', 4.30, 1, 0, 2, 4),
('2024-03-01', 4.20, 1, 0, 2, 4),
('2024-01-01', 312.50, 1, 0, 3, 8),
('2024-02-01', 315.80, 1, 0, 3, 8),
('2024-03-01', 318.20, 1, 0, 3, 8),
('2024-01-01', 5.20, 1, 0, 5, 4),
('2024-02-01', 5.10, 1, 0, 5, 4),
('2024-03-01', 4.90, 1, 0, 5, 4),
('2024-01-01', 2.10, 1, 0, 6, 2),
('2024-04-01', 2.80, 1, 0, 6, 2),
('2024-07-01', 3.10, 1, 0, 6, 2),
('2024-01-01', 650000.00, 1, 0, 9, 9),
('2024-02-01', 658000.00, 1, 0, 9, 9),
('2024-03-01', 662500.00, 1, 0, 9, 9),
('2024-01-01', 35.50, 1, 0, 7, 7),
('2024-02-01', 35.80, 1, 0, 7, 7),
('2024-03-01', 36.10, 1, 0, 7, 7),
('2024-01-01', 285.60, 1, 0, 4, 8),
('2024-02-01', 287.90, 1, 0, 4, 8),
('2024-03-01', 290.10, 1, 0, 4, 8);

INSERT INTO DOCUMENT (TITLE, PUBLICATIONDATE, SENTIMENTSCORE, DOCTYPE) VALUES
('FOMC Meeting Minutes January 2024', '2024-01-31', 0.1200, 'policy'),
('FOMC Meeting Minutes March 2024', '2024-03-20', -0.0500, 'policy'),
('CBO Economic Outlook 2024', '2024-02-15', 0.2300, 'policy'),
('Texas Economic Development Report', '2024-01-10', 0.4500, 'news'),
('California Housing Market Analysis', '2024-02-20', -0.1800, 'news'),
('NYC Regional Growth Study 2024', '2024-03-05', 0.3100, 'research'),
('Federal Reserve Annual Report 2023', '2024-02-01', 0.0800, 'policy'),
('Boston Metro Economic Review', '2024-03-15', 0.2700, 'research');

INSERT INTO DOCUMENT_REGION (DOCUMENTID, REGIONID) VALUES
(1, 1), (1, 2), (1, 5), (1, 6),
(2, 1), (2, 7),
(3, 5), (3, 6), (3, 1),
(4, 5), (4, 8),
(5, 6), (5, 2),
(6, 1), (6, 3),
(7, 1), (7, 2), (7, 5), (7, 6), (7, 7),
(8, 9), (8, 10);

INSERT INTO USER (NAME, EMAIL, ROLE, ORGANIZATION) VALUES
('Alice Johnson', 'alice.j@econpulse.org', 'analyst', 'EconPulse Research'),
('Bob Martinez', 'bob.m@policyinst.gov', 'policy_officer', 'Federal Policy Institute'),
('Carol Chen', 'carol.c@fingroup.com', 'advisor', 'National Finance Group'),
('David Kim', 'david.k@econpulse.org', 'analyst', 'EconPulse Research'),
('Emma Williams', 'emma.w@statehouse.gov', 'policy_officer', NULL);

INSERT INTO ANALYTICS_TARGET (TARGETTYPE, DESCRIPTION, REGIONID, INDUSTRYID) VALUES
('REGION', 'New York Metro analysis', 1, NULL),
('REGION', 'Los Angeles Metro analysis', 2, NULL),
('REGION', 'Texas State analysis', 5, NULL),
('REGION', 'California State analysis', 6, NULL),
('INDUSTRY', 'Manufacturing sector analysis', NULL, 1),
('INDUSTRY', 'Finance and Insurance analysis', NULL, 2),
('INDUSTRY', 'Healthcare sector analysis', NULL, 4),
('REGION', 'Boston Metro analysis', 9, NULL);

INSERT INTO USER_QUERY (QUERYDATE, QUERYTYPE, DATERANGESTART, DATERANGEEND, USERID, TARGETID) VALUES
('2024-01-15', 'trend', '2023-01-01', '2024-01-01', 1, 1),
('2024-01-20', 'comparison', '2023-01-01', '2024-01-01', 1, 2),
('2024-02-01', 'policy_impact', '2022-01-01', '2024-01-01', 2, 3),
('2024-02-10', 'risk', '2023-06-01', '2024-02-01', 3, 4),
('2024-02-15', 'trend', '2023-01-01', '2024-02-01', 4, 5),
('2024-02-20', 'comparison', '2023-01-01', '2024-02-01', 4, 6),
('2024-03-01', 'trend', '2023-01-01', '2024-03-01', 5, 3),
('2024-03-05', 'policy_impact', '2022-06-01', '2024-03-01', 2, 1),
('2024-03-10', 'risk', '2023-01-01', '2024-03-01', 3, 7),
('2024-03-15', 'trend', '2023-06-01', '2024-03-01', 1, 8);