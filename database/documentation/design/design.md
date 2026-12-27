# Databasedesign

Databasen er normaliseret omkring dyr, adoptioner, sundhedsbesøg, kunder,
medarbejdere og lokationer. Fælles dyredata ligger i `rescues`, mens felter der
kun gælder for bestemte arter, ligger i særskilte undertabeller.

Mange-til-mange-relationer håndteres med junction-tabeller. Fremmednøgler
beskytter relationerne, og kontroller der må gælde uanset klienter ligger i
databasen som `CHECK`-begrænsninger, standardværdier og triggers.

De præcise felter og datatyper findes i
[databasestrukturen](../structure.md) og i
[`The_Whole_Shabang.sql`](../../migrations/The_Whole_Shabang.sql).