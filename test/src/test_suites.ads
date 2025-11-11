--  MGED Socket Test Suites
--
--  Aggregates all test packages into a single test suite

with AUnit.Test_Suites;

package Test_Suites is

   function Suite return AUnit.Test_Suites.Access_Test_Suite;

end Test_Suites;
