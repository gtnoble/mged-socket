--  MGED Socket Protocol Tests
--
--  Test package for protocol encoding and decoding

with AUnit;
with AUnit.Test_Fixtures;

package MGED_Socket_Protocol_Tests is

   type Test is new AUnit.Test_Fixtures.Test_Fixture with null record;

   --  Test protocol encoding
   procedure Test_Encode_Simple_Command (T : in out Test);
   procedure Test_Encode_Command_With_Args (T : in out Test);
   procedure Test_Encode_Empty_Args (T : in out Test);

   --  Test input validation
   procedure Test_Validate_Accepts_Valid_Input (T : in out Test);
   procedure Test_Validate_Rejects_FS (T : in out Test);
   procedure Test_Validate_Rejects_GS (T : in out Test);
   procedure Test_Validate_Rejects_RS (T : in out Test);

   --  Test response decoding
   procedure Test_Decode_OK_Response (T : in out Test);
   procedure Test_Decode_ERR_Response (T : in out Test);
   procedure Test_Decode_Malformed_Response (T : in out Test);

end MGED_Socket_Protocol_Tests;
