--  MGED Socket Client API
--
--  High-level client interface for connecting to MGED socket server
--  and executing commands. This is the main public API for users.

package MGED_Socket.Client is

   --  Connect to MGED socket server
   --  @param Conn Connection object
   --  @param Socket_Path Path to Unix domain socket (e.g., "/tmp/mged.sock")
   --  @param Timeout Timeout in milliseconds for socket operations (default: 5000ms)
   --  Raises Connection_Error if connection fails
   procedure Connect
     (Conn        : in out Connection;
      Socket_Path : String;
      Timeout     : Timeout_MS := Default_Timeout);

   --  Execute command with no arguments
   --  @param Conn Connection object
   --  @param Command Command name (e.g., "ls", "tops")
   --  @return Command result string
   --  Raises Command_Error if server returns ERR status
   --  Raises Timeout_Error if no response within timeout
   --  Raises Invalid_Input_Error if command contains delimiters
   function Execute_Command
     (Conn    : Connection;
      Command : String) return String;

   --  Execute command with single argument
   --  @param Conn Connection object
   --  @param Command Command name
   --  @param Arg Single argument
   --  @return Command result string
   function Execute_Command
     (Conn    : Connection;
      Command : String;
      Arg     : String) return String;

   --  Execute command with multiple arguments
   --  @param Conn Connection object
   --  @param Command Command name
   --  @param Args Array of arguments
   --  @return Command result string
   function Execute_Command
     (Conn    : Connection;
      Command : String;
      Args    : String_Array) return String;

   --  Disconnect from MGED server
   --  This is called automatically by Finalize, but can be called manually
   procedure Disconnect (Conn : in out Connection);

end MGED_Socket.Client;
