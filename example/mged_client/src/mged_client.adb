--  MGED Socket Client Example
--  Demonstrates interactive and batch mode usage of MGED_Socket library

with Ada.Text_IO;           use Ada.Text_IO;
with Ada.Command_Line;      use Ada.Command_Line;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Ada.Strings.Fixed;
with Ada.Exceptions;

with MGED_Socket;           use MGED_Socket;
with MGED_Socket.Client;    use MGED_Socket.Client;
with MGED_Socket.Exceptions;

procedure MGED_Client is

   --  Print usage information
   procedure Print_Usage is
   begin
      Put_Line ("Usage: " & Command_Name & " [-b] <socket_path>");
      Put_Line ("Connect to MGED socket server");
      New_Line;
      Put_Line ("Options:");
      Put_Line ("  -b           Batch mode (read commands from stdin)");
      Put_Line ("  -h           Show this help");
      New_Line;
      Put_Line ("Examples:");
      Put_Line ("  Interactive mode:");
      Put_Line ("    " & Command_Name & " /tmp/mged.sock");
      New_Line;
      Put_Line ("  Batch mode:");
      Put_Line ("    echo 'ls' | " & Command_Name & " -b /tmp/mged.sock");
      Put_Line ("    " & Command_Name & " -b /tmp/mged.sock < commands.txt");
   end Print_Usage;

   --  Print help information for interactive mode
   procedure Print_Help is
   begin
      New_Line;
      Put_Line ("MGED Socket Client Help");
      Put_Line ("======================");
      New_Line;
      Put_Line ("This client sends commands to an MGED socket server.");
      Put_Line ("Type any MGED command and press Enter to execute it.");
      New_Line;
      Put_Line ("Examples:");
      Put_Line ("  ls                       - List objects");
      Put_Line ("  make sph.s sph 0 0 0 5   - Create a sphere");
      Put_Line ("  draw sph.s               - Draw the sphere");
      Put_Line ("  units mm                 - Set units to millimeters");
      New_Line;
      Put_Line ("Special commands:");
      Put_Line ("  exit, quit  - Exit this client");
      Put_Line ("  help        - Show this help");
      New_Line;
   end Print_Help;

   --  Trim whitespace from both ends of a string
   function Trim (S : String) return String is
      use Ada.Strings.Fixed;
      use Ada.Strings;
   begin
      return Trim (S, Both);
   end Trim;

   --  Split command line into words (simple whitespace tokenization)
   function Split_Command (Line : String) return String_Array is
      Max_Args : constant := 256;
      Args : array (1 .. Max_Args) of Unbounded_String;
      Arg_Count : Natural := 0;
      Pos : Positive := Line'First;
      Word_Start : Positive;
   begin
      --  Skip leading whitespace
      while Pos <= Line'Last
        and then (Line (Pos) = ' ' or else Line (Pos) = ASCII.HT)
      loop
         Pos := Pos + 1;
      end loop;

      --  Extract words separated by whitespace
      while Pos <= Line'Last loop
         Word_Start := Pos;

         --  Find end of word
         while Pos <= Line'Last
           and then (Line (Pos) /= ' ' and then Line (Pos) /= ASCII.HT)
         loop
            Pos := Pos + 1;
         end loop;

         --  Store word
         Arg_Count := Arg_Count + 1;
         Args (Arg_Count) :=
           To_Unbounded_String (Line (Word_Start .. Pos - 1));

         --  Skip whitespace
         while Pos <= Line'Last
           and then (Line (Pos) = ' ' or else Line (Pos) = ASCII.HT)
         loop
            Pos := Pos + 1;
         end loop;
      end loop;

      --  Return correctly sized array
      declare
         Result : String_Array (1 .. Arg_Count);
      begin
         for I in 1 .. Arg_Count loop
            Result (I) := Args (I);
         end loop;
         return Result;
      end;
   end Split_Command;

   --  Execute a command and display the result
   procedure Execute_And_Display (Conn : Connection; Line : String) is
      Result : Unbounded_String;
      Trimmed : constant String := Trim (Line);
   begin
      if Trimmed'Length = 0 then
         return;
      end if;

      --  Split command into arguments
      declare
         Args : constant String_Array := Split_Command (Trimmed);
      begin
         if Args'Length = 0 then
            return;
         elsif Args'Length = 1 then
            --  No arguments
            Result := To_Unbounded_String (
               Execute_Command (Conn, To_String (Args (Args'First))));
         elsif Args'Length = 2 then
            --  Single argument
            Result := To_Unbounded_String (
               Execute_Command (
                  Conn,
                  To_String (Args (Args'First)),
                  To_String (Args (Args'First + 1))));
         else
            --  Multiple arguments
            declare
               Command : constant String := To_String (Args (Args'First));
               Cmd_Args : String_Array (1 .. Args'Length - 1);
            begin
               for I in Cmd_Args'Range loop
                  Cmd_Args (I) := Args (Args'First + I);
               end loop;
               Result := To_Unbounded_String (
                  Execute_Command (Conn, Command, Cmd_Args));
            end;
         end if;

         --  Display result
         if Length (Result) > 0 then
            New_Line;
            Put_Line (To_String (Result));
         end if;
      end;
   exception
      when E : MGED_Socket.Exceptions.Command_Error =>
         Put_Line ("Command error: " &
                   Ada.Exceptions.Exception_Message (E));
      when E : MGED_Socket.Exceptions.Protocol_Error =>
         Put_Line ("Protocol error: " &
                   Ada.Exceptions.Exception_Message (E));
      when E : MGED_Socket.Exceptions.Timeout_Error =>
         Put_Line ("Timeout error: " &
                   Ada.Exceptions.Exception_Message (E));
      when E : MGED_Socket.Exceptions.Invalid_Input_Error =>
         Put_Line ("Invalid input: " &
                   Ada.Exceptions.Exception_Message (E));
   end Execute_And_Display;

   --  Run in interactive mode
   procedure Run_Interactive (Conn : Connection) is
      Line : String (1 .. 1024);
      Last : Natural;
   begin
      Put_Line ("MGED Socket Client (Interactive Mode)");
      Put_Line ("======================================");
      New_Line;
      Put_Line ("Enter MGED commands one per line. " &
                "Commands are sent automatically.");
      Put_Line ("Special commands: 'exit', 'quit', or 'help'");
      Put_Line ("Press Ctrl+D (Unix) or Ctrl+Z (Windows) to exit.");
      New_Line;

      loop
         Put ("mged> ");
         Flush;

         begin
            Get_Line (Line, Last);
         exception
            when End_Error =>
               --  Ctrl+D pressed
               exit;
         end;

         declare
            Input : constant String := Trim (Line (1 .. Last));
         begin
            if Input'Length = 0 then
               --  Empty line
               null;
            elsif Input = "exit" or else Input = "quit" then
               exit;
            elsif Input = "help" then
               Print_Help;
            else
               Execute_And_Display (Conn, Input);
            end if;
         end;
      end loop;

      New_Line;
      Put_Line ("Goodbye!");
   end Run_Interactive;

   --  Run in batch mode
   procedure Run_Batch (Conn : Connection) is
      Line : String (1 .. 1024);
      Last : Natural;
   begin
      loop
         begin
            Get_Line (Line, Last);
         exception
            when End_Error =>
               exit;
         end;

         declare
            Input : constant String := Trim (Line (1 .. Last));
         begin
            --  Skip empty lines and comments
            if Input'Length = 0
              or else Input (Input'First) = '#'
            then
               null;
            else
               Execute_And_Display (Conn, Input);
            end if;
         end;
      end loop;
   end Run_Batch;

   --  Main program
   Batch_Mode : Boolean := False;
   Socket_Path : Unbounded_String;
   Conn : Connection;

begin
   --  Parse command-line arguments
   declare
      I : Positive := 1;
   begin
      while I <= Argument_Count loop
         if Argument (I) = "-b" then
            Batch_Mode := True;
         elsif Argument (I) = "-h" then
            Print_Usage;
            Set_Exit_Status (Success);
            return;
         elsif Argument (I)'Length > 0 and then Argument (I) (1) /= '-' then
            Socket_Path := To_Unbounded_String (Argument (I));
         else
            Put_Line (Standard_Error, "Unknown option: " & Argument (I));
            New_Line (Standard_Error);
            Print_Usage;
            Set_Exit_Status (Failure);
            return;
         end if;
         I := I + 1;
      end loop;
   end;

   --  Validate socket path provided
   if Length (Socket_Path) = 0 then
      Put_Line (Standard_Error, "Error: socket path required");
      New_Line (Standard_Error);
      Print_Usage;
      Set_Exit_Status (Failure);
      return;
   end if;

   --  Connect to server
   begin
      Connect (Conn, To_String (Socket_Path));
   exception
      when E : MGED_Socket.Exceptions.Connection_Error =>
         Put_Line (Standard_Error, "Failed to connect: " &
                   Ada.Exceptions.Exception_Message (E));
         Set_Exit_Status (Failure);
         return;
      when E : MGED_Socket.Exceptions.Timeout_Error =>
         Put_Line (Standard_Error, "Connection timeout: " &
                   Ada.Exceptions.Exception_Message (E));
         Set_Exit_Status (Failure);
         return;
   end;

   --  Run in appropriate mode
   begin
      if Batch_Mode then
         Run_Batch (Conn);
      else
         Run_Interactive (Conn);
      end if;
   exception
      when E : MGED_Socket.Exceptions.Connection_Error =>
         Put_Line (Standard_Error, "Connection lost: " &
                   Ada.Exceptions.Exception_Message (E));
         Set_Exit_Status (Failure);
   end;

   --  Disconnect (automatic via controlled type, but explicit for clarity)
   Disconnect (Conn);
   Set_Exit_Status (Success);

end MGED_Client;
