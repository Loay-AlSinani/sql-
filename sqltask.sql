
IF OBJECT_ID('dbo.Works_On','U') IS NOT NULL DROP TABLE dbo.Works_On;
IF OBJECT_ID('dbo.Dependent','U') IS NOT NULL DROP TABLE dbo.Dependent;
IF OBJECT_ID('dbo.Project','U') IS NOT NULL DROP TABLE dbo.Project;
IF OBJECT_ID('dbo.Employee','U') IS NOT NULL DROP TABLE dbo.Employee;
IF OBJECT_ID('dbo.Department','U') IS NOT NULL DROP TABLE dbo.Department;

CREATE TABLE dbo.Department (
    DNum INT NOT NULL,
    DName VARCHAR(100) NOT NULL,
    Location VARCHAR(100) NULL,
    ManagerSSN VARCHAR(15) NULL,
    HireDate DATE NULL,
    CONSTRAINT PK_Department PRIMARY KEY (DNum),
    CONSTRAINT UQ_Department_DName UNIQUE (DName)
);

CREATE TABLE dbo.Employee (
    SSN VARCHAR(15) NOT NULL,
    FName VARCHAR(50) NOT NULL,
    LName VARCHAR(50) NOT NULL,
    BDate DATE NOT NULL,
    Gender CHAR(1) NOT NULL,
    DNum INT NOT NULL,
    ManagerSSN VARCHAR(15) NULL,
    CONSTRAINT PK_Employee PRIMARY KEY (SSN),
    CONSTRAINT CK_Employee_Gender CHECK (Gender IN ('M','F')),
    CONSTRAINT CK_Employee_NotSelfManager CHECK (ManagerSSN IS NULL OR ManagerSSN <> SSN),
    CONSTRAINT FK_Employee_Department FOREIGN KEY (DNum) REFERENCES dbo.Department(DNum) ON UPDATE NO ACTION ON DELETE NO ACTION,
    CONSTRAINT FK_Employee_Manager FOREIGN KEY (ManagerSSN) REFERENCES dbo.Employee(SSN) ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE INDEX IX_Employee_Department ON dbo.Employee (DNum);
CREATE INDEX IX_Employee_ManagerSSN ON dbo.Employee (ManagerSSN);

ALTER TABLE dbo.Department ADD CONSTRAINT FK_Department_Manager FOREIGN KEY (ManagerSSN) REFERENCES dbo.Employee(SSN) ON UPDATE NO ACTION ON DELETE SET NULL;

CREATE TABLE dbo.Project (
    PNumber INT NOT NULL,
    PName VARCHAR(100) NOT NULL,
    Location VARCHAR(100) NULL,
    City VARCHAR(100) NULL,
    DNum INT NOT NULL,
    CONSTRAINT PK_Project PRIMARY KEY (PNumber),
    CONSTRAINT UQ_Project_PName UNIQUE (PName),
    CONSTRAINT FK_Project_Department FOREIGN KEY (DNum) REFERENCES dbo.Department(DNum) ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE INDEX IX_Project_Department ON dbo.Project (DNum);

CREATE TABLE dbo.Works_On (
    SSN VARCHAR(15) NOT NULL,
    PNumber INT NOT NULL,
    WHours INT NOT NULL,
    CONSTRAINT PK_Works_On PRIMARY KEY (SSN, PNumber),
    CONSTRAINT CK_Works_On_PositiveHours CHECK (WHours >= 0),
    CONSTRAINT FK_WorksOn_Employee FOREIGN KEY (SSN) REFERENCES dbo.Employee(SSN) ON UPDATE NO ACTION ON DELETE CASCADE,
    CONSTRAINT FK_WorksOn_Project FOREIGN KEY (PNumber) REFERENCES dbo.Project(PNumber) ON UPDATE NO ACTION ON DELETE CASCADE
);

CREATE INDEX IX_WorksOn_Employee ON dbo.Works_On (SSN);
CREATE INDEX IX_WorksOn_Project ON dbo.Works_On (PNumber);

CREATE TABLE dbo.Dependent (
    SSN VARCHAR(15) NOT NULL,
    DName VARCHAR(100) NOT NULL,
    Gender CHAR(1) NULL,
    BDate DATE NULL,
    CONSTRAINT PK_Dependent PRIMARY KEY (SSN, DName),
    CONSTRAINT CK_Dependent_Gender CHECK (Gender IN ('M','F')),
    CONSTRAINT FK_Dependent_Employee FOREIGN KEY (SSN) REFERENCES dbo.Employee(SSN) ON UPDATE NO ACTION ON DELETE CASCADE
);

CREATE INDEX IX_Dependent_Employee ON dbo.Dependent (SSN);
