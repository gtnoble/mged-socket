with Ada.Unchecked_Deallocation;
with MGED_Socket.Protocol;
with MGED_Socket.Exceptions; use MGED_Socket.Exceptions;

package body MGED_Socket.Client is

   --  Protocol-qualified names to avoid ambiguity
   use MGED_Socket.Protocol;

   procedure Connect
     (Conn        : in out Connection;
      Socket_Path : String;
      Timeout     : Timeout_MS := Default_Timeout)
   is
   begin
      if Conn.Socket /= null then
         Raise_Connection_Error
           ("Connect", "Connection already initialized");
      end if;

      Conn.Socket := new Protected_Socket;
      Conn.Socket.Initialize (Socket_Path, Timeout);
   end Connect;

   function Execute_Command
     (Conn    : Connection;
      Command : String) return String
   is
      Empty_Args : String_Array (1 .. 0);
   begin
      return Execute_Command (Conn, Command, Empty_Args);
   end Execute_Command;

   function Execute_Command
     (Conn    : Connection;
      Command : String;
      Arg     : String) return String
   is
      Args : MGED_Socket.String_Array (1 .. 1) :=
        (1 => To_Unbounded_String (Arg));
   begin
      return Execute_Command (Conn, Command, Args);
   end Execute_Command;

   function Execute_Command
     (Conn    : Connection;
      Command : String;
      Args    : String_Array) return String
   is
      Status_UB : Unbounded_String;
      Result_UB : Unbounded_String;
      Error_UB  : Unbounded_String;
   begin
      if Conn.Socket = null then
         Raise_Connection_Error ("Execute", "Not connected");
      end if;

      if not Conn.Socket.Get_Connected then
         Raise_Connection_Error ("Execute", "Not connected");
      end if;

      --  Encode and send request
      declare
         Request : constant String := Encode_Request (Command, Args);
      begin
         Conn.Socket.Send_Data (Request);
      end;

      --  Receive and decode response
      declare
         Response : Unbounded_String;
      begin
         Conn.Socket.Receive_Data (Response);

         Decode_Response (To_String (Response), Status_UB, Result_UB, Error_UB);

         --  Check status and return result or raise exception
         if To_String (Status_UB) = "OK" then
            return To_String (Result_UB);
         elsif To_String (Status_UB) = "ERR" then
            Raise_Command_Error (Command, To_String (Error_UB));
            return "";  --  Never reached, but satisfy compiler
         else
            Raise_Protocol_Error ("Execute",
              "Invalid status: " & To_String (Status_UB));
            return "";  --  Never reached, but satisfy compiler
         end if;
      end;
   end Execute_Command;

   procedure Disconnect (Conn : in out Connection) is
      procedure Free is new Ada.Unchecked_Deallocation
        (Protected_Socket, Protected_Socket_Access);
   begin
      if Conn.Socket /= null then
         Conn.Socket.Close_Socket;
         Free (Conn.Socket);
      end if;
   end Disconnect;

end MGED_Socket.Client;
