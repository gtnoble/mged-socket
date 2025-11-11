with GNAT.Sockets; use GNAT.Sockets;
with Ada.Streams; use Ada.Streams;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with MGED_Socket.Client;
with MGED_Socket.Protocol; use MGED_Socket.Protocol;
with MGED_Socket.Exceptions; use MGED_Socket.Exceptions;

package body MGED_Socket is

   --  Protected type body
   protected body Protected_Socket is

      procedure Initialize (Path : String; Timeout_Val : Timeout_MS) is
         Address : Sock_Addr_Type (Family_Unix);
      begin
         if Connected then
            Raise_Connection_Error ("Connect", "Already connected");
         end if;

         Timeout := Timeout_Val;

         --  Create Unix domain socket
         begin
            Create_Socket (Socket, Family_Unix, Socket_Stream);
         exception
            when E : others =>
               Raise_Connection_Error ("Create", "Failed to create socket");
         end;

         --  Set up Unix socket address (Name is Unbounded_String)
         Address.Name := To_Unbounded_String (Path);

         --  Connect to server
         begin
            Connect_Socket (Socket, Address);
            Connected := True;
         exception
            when E : Socket_Error =>
               Close_Socket (Socket);
               Raise_Connection_Error
                 ("Connect", "Failed to connect to " & Path);
         end;
      end Initialize;

      procedure Send_Data (Data : String) is
         Last : Stream_Element_Offset;
      begin
         if not Connected then
            Raise_Connection_Error ("Send", "Not connected");
         end if;

         declare
            Len : constant Stream_Element_Offset :=
              Stream_Element_Offset (Data'Length);
            Stream : Stream_Element_Array (1 .. Len);
         begin
            for I in Data'Range loop
               Stream (Stream_Element_Offset (I - Data'First + 1)) :=
                 Stream_Element (Character'Pos (Data (I)));
            end loop;

            Send_Socket (Socket, Stream, Last);

            if Last /= Stream'Last then
               Raise_Connection_Error ("Send", "Incomplete send");
            end if;
         end;
      end Send_Data;

      entry Receive_Data (Data : out Unbounded_String) when Connected is
         Buffer    : Stream_Element_Array (1 .. 4096);
         Last      : Stream_Element_Offset;
         Found_FS  : Boolean := False;
         Selector  : Selector_Type;
         R_Set     : Socket_Set_Type;
         W_Set     : Socket_Set_Type;
         Status    : Selector_Status;
         Timeout_Val : constant Duration := Duration (Timeout) / 1000.0;
      begin
         Data := Null_Unbounded_String;

         Create_Selector (Selector);

         --  Read until FS terminator found
         while not Found_FS loop
            --  Wait for data with timeout
            Empty (R_Set);
            Empty (W_Set);
            Set (R_Set, Socket);

            Check_Selector (Selector, R_Set, W_Set, Status, Timeout_Val);

            if Status = Expired then
               Close_Selector (Selector);
               Raise_Timeout_Error ("Receive", Timeout);
            end if;

            --  Read available data
            Receive_Socket (Socket, Buffer, Last);

            if Last = 0 then
               Close_Selector (Selector);
               Raise_Connection_Error ("Receive", "Server disconnected");
            end if;

            --  Append to buffer and check for FS terminator
            for I in 1 .. Last loop
               declare
                  C : constant Character := Character'Val (Buffer (I));
               begin
                  Append (Data, C);
                  if C = PROTOCOL_FS then
                     Found_FS := True;
                     exit;
                  end if;
               end;
            end loop;
         end loop;

         Close_Selector (Selector);
      end Receive_Data;

      function Get_Connected return Boolean is
      begin
         return Connected;
      end Get_Connected;

      procedure Close_Socket is
      begin
         if Connected then
            Close_Socket (Socket);
            Connected := False;
         end if;
      end Close_Socket;

   end Protected_Socket;

   function Is_Connected (Conn : Connection) return Boolean is
   begin
      return Conn.Socket /= null;
   end Is_Connected;

   overriding procedure Finalize (Conn : in out Connection) is
   begin
      Client.Disconnect (Conn);
   end Finalize;

end MGED_Socket;
