$title Optimal Power Generation Scheduling



$title ΟΝΟΜΑΤΕΠΩΝΥΜΑ ΚΑΙ Α.Ε.Μ.
$title Γούναρης Χρήστος, 10638
$title Παγκαλτζής Αλέξανδρος, 10786

Display "ΟΝΟΜΑΤΕΠΩΝΥΜΑ ΚΑΙ Α.Ε.Μ. ΣΥΝΤΕΛΕΣΤΩΝ: Γούναρης Χρήστος,10638,  Παγκαλτζής Αλέξανδρος,10786"



Sets
    I   "Production Units" / AgIDim, Komotini, Kremasta, Sfikia, Stratos /
    J(I) "Hydro Units"      / Kremasta, Sfikia, Stratos /
    T   "Hours"             / 1*24 /;
Alias (t, tt);

Parameters
    DATA(I,*) "Technical Data from Table 1"
    LAMBDA(T) "Energy Prices from Table 2";

TABLE DATA(I,*)
                    Pmax    Pmin    Emax    Emin    b       NLC     SUC     SDC     RU      RD      UT      DT      Pini    Tini    uini
        AgIDim      280     160     0       0       34      2500    15000   1200    170     170     12      6       0       -10     0
        Komotini    420     180     0       0       45      1600    3700    300     360     360     4       3       400     4       1
        Kremasta    300     0       1700    1000    0       0       0       0       300     300     1       1       150     10      1
        Sfikia      250     0       1250    800     0       0       0       0       250     250     1       1       0       -10     0
        Stratos     250     0       1450    700     0       0       0       0       250     250     1       1       0       -15     0;

Table lambda_data(t,*)
    price
1       37.9
2       37.1
3       35.9
4       34.9
5       32.3
6       31.5
7       27.8
8       47.8
9       64.4
10      69.7
11      71.9
12      75.7
13      81.0
14      87.9
15      85.2
16      68.2
17      63.7
18      52.4
19      48.9
20      62.6
21      78.5
22      81.9
23      70.5
24      70.0;

Variables
    Profit          "Total Profit (€)"
    p(I,T)          "Power output of unit i at hour T (MW)"
    u(I,T)          "Commitment status (binary),binary variable equal to 1 if unit i is committed at hour T"
    y(I,T)          "Start-up status (binary),binary variable equal to 1 if unit i is started-up at hour T"
    z(I,T)          "Shut-down status (binary),binary variable equal to 1 if unit i is shut-down at hour T";

Binary Variables u, y, z;


Equations
    Objective       "Maximize profit"
    MinUpTime(I,T)  "Constraint (1),minimum up time of plant I at time T"
    MinDownTime(I,T) "Constraint (2),minimum down time of plant I at time T"
    StateTransition(I,T) "Constraint (3)"
    NoSimultaneous(I,T) "Constraint (4)"
    MinPower(I,T)   "Constraint (5),minimum power output of plant I at time T"
    MaxPower(I,T)   "Constraint (6),maximum power output of plant I at time T"
    RampUp(I,T)     "Constraint (7),maximum ramp up power of plant I at time T"
    RampDown(I,T)   "Constraint (8),maximum ramp down power of plant I at time T"
    HydroEnergyMin(J) "Constraint (9),minimum energy of hydroelectric plant J"
    HydroEnergyMax(J) "Constraint (10),maximum energy of hydroelectric plant J"
    InitialPower(I) "Constraint (11),initial power output of unit i for T=1"
    InitialStatus(I) "Constraint (12),initial Commitment status of unit I at hour T=1"
    InitialStartup(I) "Constraint (13),initial Start-up status of unit I at hour T=1"
    InitialShutdown(I) "Constraint (14),initial Shut-down status of unit I at hour T=1"
    MinUpInitial(I) "Constraint (15),initial minimum up time for plant I at time T=1"
    MinDownInitial(I) "Constraint (16),initial minimum down time for plant I, at time T=1";

* --- Objective Function ---
Objective..
    Profit =e= sum((I,T), lambda_data(T,'price') * p(I,T) 
            - (DATA(I,'NLC') * u(I,T) + DATA(I,'b') * p(I,T) + DATA(I,'SUC') * y(I,T) + DATA(I,'SDC') * z(I,T)));

* --- Minimum Up/Down Time Constraints ---
MinUpTime(I,T)$(ord(T) >= DATA(I,'UT'))..
    sum(tt$(ord(tt) >= ord(T) - DATA(I,'UT') + 1 and ord(tt) <= ord(T)), y(I,tt)) =l= u(I,T);

MinDownTime(I,T)$(ord(T) >= DATA(I,'DT'))..
    sum(tt$(ord(tt) >= ord(T) - DATA(I,'DT') + 1 and ord(tt) <= ord(T)), z(I,tt)) =l= 1 - u(I,T);

* --- State Transition Constraints ---
StateTransition(I,T)$(ord(T) >= 2)..
    y(I,T) - z(I,T) =e= u(I,T) - u(I,T-1);

NoSimultaneous(I,T)..
    y(I,T) + z(I,T) =l= 1;

* --- Power Limits ---
MinPower(I,T)..
    p(I,T) =g= DATA(I,'Pmin') * u(I,T);

MaxPower(I,T)..
    p(I,T) =l= DATA(I,'Pmax') * u(I,T);

* --- Ramping Constraints ---
RampUp(I,T)$(ord(T) >= 2)..
    p(I,T) - p(I,T-1) =l= DATA(I,'RU');

RampDown(I,T)$(ord(T) >= 2)..
    p(I,T-1) - p(I,T) =l= DATA(I,'RD');

* --- Hydroelectric Energy Constraints ---
HydroEnergyMin(J)..
    sum(T, p(J,T)) =g= DATA(J,'Emin');

HydroEnergyMax(J)..
    sum(T, p(J,T)) =l= DATA(J,'Emax');

* --- Initial Conditions ---
InitialPower(I)..
    p(I,'1') =e= DATA(I,'Pini');

InitialStatus(I)..
    u(I,'1') =e= DATA(I,'uini');

InitialStartup(I)$(DATA(I,'Tini') > 0)..
    y(I,'1') =e= 1;

InitialShutdown(I)$(DATA(I,'Tini') < 0)..
    z(I,'1') =e= 1;

MinUpInitial(I)$(DATA(I,'Tini') > 0 and DATA(I,'Tini') < DATA(I,'UT'))..
    sum(T$(ord(T) <= (DATA(I,'UT') - DATA(I,'Tini'))), u(I,T)) =e= (DATA(I,'UT') - DATA(I,'Tini'));

MinDownInitial(I)$(DATA(I,'Tini') < 0 and abs(DATA(I,'Tini')) < DATA(I,'DT'))..
    sum(T$(ord(T) <= (DATA(I,'DT') + DATA(I,'Tini'))), u(I,T)) =e= 0;

Model UnitCommitment /all/;
Solve UnitCommitment using MIP maximizing Profit;

* --- Display Results ---
Display "Unit Power Output",p.l;
Display "Unit Status", u.l
Display "Unit Commitment",y.l
Display "Unit Decommitment",z.l
Display "Total System Profit", Profit.l;