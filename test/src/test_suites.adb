with AUnit.Test_Caller;
with MGED_Socket_Protocol_Tests;

package body Test_Suites is

   package Protocol_Caller is new AUnit.Test_Caller
     (MGED_Socket_Protocol_Tests.Test);

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
      Result : constant AUnit.Test_Suites.Access_Test_Suite :=
        new AUnit.Test_Suites.Test_Suite;
   begin
      --  Protocol tests
      Result.Add_Test
        (Protocol_Caller.Create
           ("Test Encode Simple Command",
            MGED_Socket_Protocol_Tests.Test_Encode_Simple_Command'Access));

      Result.Add_Test
        (Protocol_Caller.Create
           ("Test Encode Command With Args",
            MGED_Socket_Protocol_Tests.Test_Encode_Command_With_Args'Access));

      Result.Add_Test
        (Protocol_Caller.Create
           ("Test Encode Empty Args",
            MGED_Socket_Protocol_Tests.Test_Encode_Empty_Args'Access));

      Result.Add_Test
        (Protocol_Caller.Create
           ("Test Validate Accepts Valid Input",
            MGED_Socket_Protocol_Tests.Test_Validate_Accepts_Valid_Input'Access));

      Result.Add_Test
        (Protocol_Caller.Create
           ("Test Validate Rejects FS",
            MGED_Socket_Protocol_Tests.Test_Validate_Rejects_FS'Access));

      Result.Add_Test
        (Protocol_Caller.Create
           ("Test Validate Rejects GS",
            MGED_Socket_Protocol_Tests.Test_Validate_Rejects_GS'Access));

      Result.Add_Test
        (Protocol_Caller.Create
           ("Test Validate Rejects RS",
            MGED_Socket_Protocol_Tests.Test_Validate_Rejects_RS'Access));

      Result.Add_Test
        (Protocol_Caller.Create
           ("Test Decode OK Response",
            MGED_Socket_Protocol_Tests.Test_Decode_OK_Response'Access));

      Result.Add_Test
        (Protocol_Caller.Create
           ("Test Decode ERR Response",
            MGED_Socket_Protocol_Tests.Test_Decode_ERR_Response'Access));

      Result.Add_Test
        (Protocol_Caller.Create
           ("Test Decode Malformed Response",
            MGED_Socket_Protocol_Tests.Test_Decode_Malformed_Response'Access));

      return Result;
   end Suite;

end Test_Suites;
