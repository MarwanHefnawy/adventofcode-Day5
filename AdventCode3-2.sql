--Part2
drop table if exists ##TSingleChar;
go
declare @x varchar(max)='..#....
....#..
.#....#
...#...
#....#.
..#....
....#..';

select *
into ##TSingleChar
from (select @x n)x;
------------
DROP TABLE IF EXISTS ##t;

SELECT x.ordinal                  [Row],
       y.value                    [Column],
       Substring(t.val,y.value,1) chr,
       t.l Lenght
INTO   ##t
FROM   ##tsinglechar a
       CROSS APPLY String_split (a.n,Char(10),1) x
       CROSS APPLY(SELECT Replace(x.VALUE,Char(13),'')                   val,
                          Convert(INT,Len(Replace(x.VALUE,Char(13),''))) l)t
       CROSS APPLY Generate_series(1, t.l) y

--order by x.Ordinal;

CREATE UNIQUE CLUSTERED INDEX idx ON ##t([Row],[Column]);
CREATE UNIQUE INDEX idx1 ON ##t([Row],[Column]) INCLUDE(chr) WHERE chr='#';

SELECT   a.*,
         b.*
         
FROM     ##t a
cross apply generate_series(0,a.Lenght-1) Rotation
         CROSS APPLY (SELECT b.[Row]    brow,
                             b.[Column] bcolumn,
                             c.crow,
                             c.ccolumn,
                             c.drow,
                             c.dcolumn
                      FROM   ##t b
                             CROSS APPLY (SELECT c.[Row]    crow,
                                                 c.[Column] ccolumn,
                                                 d.[Row]    drow,
                                                 d.[Column] dcolumn
                                          FROM   ##t c
                                                 CROSS APPLY (SELECT [Row],
                                                                     [Column]
                                                              FROM   ##t d
                                                              WHERE  d.[Row] = c.[Row]+Rotation.value
                                                                     AND d.[Column] = b.[Column]-Rotation.value
                                                                     AND d.chr = '#')d
                                          WHERE  c.[Row] - a.[Row] = b.[Column] - a.[Column]
                                                 AND c.[Column] = a.[Column]-Rotation.value
                                                 AND c.chr = '#')c
                      WHERE  b.[Row] =Rotation.value+a.[Row]
                             AND b.[Column] > a.[Column]
                             AND b.chr = '#') b
WHERE    a.chr = '#'
ORDER BY a.[Row],
         a.[Column],
         b.brow,
         b.bcolumn