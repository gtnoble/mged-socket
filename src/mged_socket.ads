--  MGED Socket Library - Root Package
--
--  Ada client library for BRL-CAD's MGED socket server interface.
--  Provides high-level, task-safe API for executing geometry editing
--  commands over Unix domain sockets.

with Ada.Finalization;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with GNAT.Sockets; use GNAT.Sockets;

package MGED_Socket is

   --  Timeout in milliseconds for socket operations
   subtype Timeout_MS is Natural;
   Default_Timeout : constant Timeout_MS := 5000;

   --  Array of strings for command arguments (no pointers needed!)
   type String_Array is array (Positive range <>) of Unbounded_String;

   --  Connection to MGED socket server
   --  This type extends Limited_Controlled to ensure automatic socket
   --  cleanup when the connection goes out of scope.
   type Connection is new Ada.Finalization.Limited_Controlled
     with private;

   --  Check if connection is established
   function Is_Connected (Conn : Connection) return Boolean;

private

   --  Protected type for thread-safe socket operations
   protected type Protected_Socket is
      procedure Initialize (Path : String; Timeout_Val : Timeout_MS);
      procedure Send_Data (Data : String);
      entry Receive_Data (Data : out Unbounded_String);
      function Get_Connected return Boolean;
      procedure Close_Socket;
   private
      Socket     : Socket_Type;
      Connected  : Boolean := False;
      Timeout    : Timeout_MS := Default_Timeout;
   end Protected_Socket;

   type Protected_Socket_Access is access all Protected_Socket;

   type Connection is new Ada.Finalization.Limited_Controlled with record
      Socket : Protected_Socket_Access := null;
   end record;

   --  Finalize override to close socket automatically
   overriding procedure Finalize (Conn : in out Connection);

end MGED_Socket;
