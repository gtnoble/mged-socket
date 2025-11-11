with AUnit.Assertions; use AUnit.Assertions;
with MGED_Socket.Protocol;
with MGED_Socket.Exceptions;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;

package body MGED_Socket_Protocol_Tests is

   procedure Test_Encode_Simple_Command (T : in out Test) is
      pragma Unreferenced (T);
      use MGED_Socket.Protocol;
      use MGED_Socket;
      Empty_Args : String_Array (1 .. 0);
      Result : constant String := Encode_Request ("ls", Empty_Args);
      Expected : constant String := "ls" & PROTOCOL_FS;
   begin
      Assert (Result = Expected, "Encoded 'ls' command incorrectly");
   end Test_Encode_Simple_Command;

   procedure Test_Encode_Command_With_Args (T : in out Test) is
      pragma Unreferenced (T);
      use MGED_Socket.Protocol;
      use MGED_Socket;
      Args : String_Array (1 .. 2) := (To_Unbounded_String ("sphere.s"),
                                       To_Unbounded_String ("sph"));
      Result : constant String := Encode_Request ("in", Args);
      Expected : constant String :=
        "in" & PROTOCOL_GS & "sphere.s" & PROTOCOL_GS & "sph" &
        PROTOCOL_FS;
   begin
      Assert (Result = Expected, "Encoded 'in' command with args incorrectly");
   end Test_Encode_Command_With_Args;

   procedure Test_Encode_Empty_Args (T : in out Test) is
      pragma Unreferenced (T);
      use MGED_Socket.Protocol;
      use MGED_Socket;
      Empty_Args : String_Array (1 .. 0);
      Result : constant String := Encode_Request ("help", Empty_Args);
      Expected : constant String := "help" & PROTOCOL_FS;
   begin
      Assert (Result = Expected, "Encoded empty args incorrectly");
   end Test_Encode_Empty_Args;

   procedure Test_Validate_Accepts_Valid_Input (T : in out Test) is
      pragma Unreferenced (T);
      use MGED_Socket.Protocol;
   begin
      Validate_Input ("ls", "command");
      Validate_Input ("This is a valid string!", "test");
      Validate_Input ("123abc", "test");
   end Test_Validate_Accepts_Valid_Input;

   procedure Test_Validate_Rejects_FS (T : in out Test) is
      pragma Unreferenced (T);
      use MGED_Socket.Protocol;
      use MGED_Socket.Exceptions;
      Failed : Boolean := False;
   begin
      begin
         Validate_Input ("bad" & PROTOCOL_FS & "string", "test");
      exception
         when Invalid_Input_Error =>
            Failed := True;
      end;
      Assert (Failed, "Should reject FS character");
   end Test_Validate_Rejects_FS;

   procedure Test_Validate_Rejects_GS (T : in out Test) is
      pragma Unreferenced (T);
      use MGED_Socket.Protocol;
      use MGED_Socket.Exceptions;
      Failed : Boolean := False;
   begin
      begin
         Validate_Input ("bad" & PROTOCOL_GS & "string", "test");
      exception
         when Invalid_Input_Error =>
            Failed := True;
      end;
      Assert (Failed, "Should reject GS character");
   end Test_Validate_Rejects_GS;

   procedure Test_Validate_Rejects_RS (T : in out Test) is
      pragma Unreferenced (T);
      use MGED_Socket.Protocol;
      use MGED_Socket.Exceptions;
      Failed : Boolean := False;
   begin
      begin
         Validate_Input ("bad" & PROTOCOL_RS & "string", "test");
      exception
         when Invalid_Input_Error =>
            Failed := True;
      end;
      Assert (Failed, "Should reject RS character");
   end Test_Validate_Rejects_RS;

   procedure Test_Decode_OK_Response (T : in out Test) is
      pragma Unreferenced (T);
      use MGED_Socket.Protocol;
      Status, Result, Error : Unbounded_String;
      Response : constant String :=
        "OK" & PROTOCOL_GS & "command output" & PROTOCOL_GS & PROTOCOL_FS;
   begin
      Decode_Response (Response, Status, Result, Error);
      Assert (To_String (Status) = "OK", "Status should be OK");
      Assert (To_String (Result) = "command output", "Result incorrect");
   end Test_Decode_OK_Response;

   procedure Test_Decode_ERR_Response (T : in out Test) is
      pragma Unreferenced (T);
      use MGED_Socket.Protocol;
      Status, Result, Error : Unbounded_String;
      Response : constant String :=
        "ERR" & PROTOCOL_GS & PROTOCOL_GS & "error message" & PROTOCOL_FS;
   begin
      Decode_Response (Response, Status, Result, Error);
      Assert (To_String (Status) = "ERR", "Status should be ERR");
      Assert (To_String (Error) = "error message", "Error message incorrect");
   end Test_Decode_ERR_Response;

   procedure Test_Decode_Malformed_Response (T : in out Test) is
      pragma Unreferenced (T);
      use MGED_Socket.Protocol;
      use MGED_Socket.Exceptions;
      Status, Result, Error : Unbounded_String;
      Response : constant String := "incomplete";
      Failed : Boolean := False;
   begin
      begin
         Decode_Response (Response, Status, Result, Error);
      exception
         when Protocol_Error =>
            Failed := True;
      end;
      Assert (Failed, "Should reject response without FS terminator");
   end Test_Decode_Malformed_Response;

end MGED_Socket_Protocol_Tests;
