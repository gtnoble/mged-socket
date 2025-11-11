--  MGED Socket Exception Hierarchy
--
--  This package defines the exception types and utility functions for
--  error handling in the MGED Socket library.

package MGED_Socket.Exceptions is

   --  Root exception for all MGED socket errors
   MGED_Error : exception;

   --  Socket connection failures (creation, connection, disconnection)
   Connection_Error : exception;

   --  Invalid protocol messages (malformed responses, missing terminators)
   Protocol_Error : exception;

   --  MGED command failures (server returned ERR status)
   Command_Error : exception;

   --  Operation timeouts (no response within configured timeout)
   Timeout_Error : exception;

   --  Invalid user input (contains protocol delimiter characters)
   Invalid_Input_Error : exception;

   --  Utility function to format consistent error messages
   --  @param Component The component where the error occurred (e.g., "Protocol", "Client")
   --  @param Operation The operation being performed (e.g., "Connect", "Encode")
   --  @param Details Specific error details
   --  @return Formatted error message string
   function Format_Error_Message
     (Component : String;
      Operation : String;
      Details   : String) return String;

   --  Raise Connection_Error with formatted message
   procedure Raise_Connection_Error
     (Operation : String;
      Details   : String);

   --  Raise Protocol_Error with formatted message
   procedure Raise_Protocol_Error
     (Operation : String;
      Details   : String);

   --  Raise Command_Error with command name and error details
   procedure Raise_Command_Error
     (Command    : String;
      Error_Msg  : String);

   --  Raise Timeout_Error with formatted message
   procedure Raise_Timeout_Error
     (Operation : String;
      Timeout   : Natural);

   --  Raise Invalid_Input_Error with field name and position
   procedure Raise_Invalid_Input_Error
     (Field    : String;
      Position : Natural);

end MGED_Socket.Exceptions;
