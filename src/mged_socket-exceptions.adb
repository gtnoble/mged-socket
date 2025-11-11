package body MGED_Socket.Exceptions is

   function Format_Error_Message
     (Component : String;
      Operation : String;
      Details   : String) return String
   is
   begin
      return Component & "." & Operation & ": " & Details;
   end Format_Error_Message;

   procedure Raise_Connection_Error
     (Operation : String;
      Details   : String)
   is
   begin
      raise Connection_Error
        with Format_Error_Message ("Connection", Operation, Details);
   end Raise_Connection_Error;

   procedure Raise_Protocol_Error
     (Operation : String;
      Details   : String)
   is
   begin
      raise Protocol_Error
        with Format_Error_Message ("Protocol", Operation, Details);
   end Raise_Protocol_Error;

   procedure Raise_Command_Error
     (Command    : String;
      Error_Msg  : String)
   is
   begin
      raise Command_Error
        with Format_Error_Message ("Command", Command, Error_Msg);
   end Raise_Command_Error;

   procedure Raise_Timeout_Error
     (Operation : String;
      Timeout   : Natural)
   is
   begin
      raise Timeout_Error
        with Format_Error_Message
               ("Timeout", Operation,
                "No response within" & Timeout'Image & " ms");
   end Raise_Timeout_Error;

   procedure Raise_Invalid_Input_Error
     (Field    : String;
      Position : Natural)
   is
   begin
      raise Invalid_Input_Error
        with Format_Error_Message
               ("Input", Field,
                "Contains protocol delimiter at position" & Position'Image);
   end Raise_Invalid_Input_Error;

end MGED_Socket.Exceptions;
