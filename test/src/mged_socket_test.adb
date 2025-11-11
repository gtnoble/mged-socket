--  MGED Socket Test Driver
--
--  Main test runner for the MGED Socket library test suite

with Ada.Text_IO;
with AUnit.Run;
with AUnit.Reporter.Text;
with Test_Suites;

procedure MGED_Socket_Test is
   procedure Runner is new AUnit.Run.Test_Runner (Test_Suites.Suite);
   Reporter : AUnit.Reporter.Text.Text_Reporter;
begin
   Ada.Text_IO.Put_Line ("MGED Socket Library Test Suite");
   Ada.Text_IO.Put_Line ("================================");
   Ada.Text_IO.New_Line;

   Runner (Reporter);
end MGED_Socket_Test;
