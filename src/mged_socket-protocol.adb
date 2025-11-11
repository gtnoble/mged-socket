with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Ada.Unchecked_Deallocation;
with MGED_Socket.Exceptions; use MGED_Socket.Exceptions;

package body MGED_Socket.Protocol is

   procedure Validate_Input (S : String; Field_Name : String) is
   begin
      for I in S'Range loop
         if S (I) = PROTOCOL_FS
           or else S (I) = PROTOCOL_GS
           or else S (I) = PROTOCOL_RS
         then
            Raise_Invalid_Input_Error (Field_Name, I - S'First + 1);
         end if;
      end loop;
   end Validate_Input;

   function Encode_Request
     (Command : String;
      Args    : MGED_Socket.String_Array) return String
   is
      Buffer : Unbounded_String;
   begin
      --  Validate command
      Validate_Input (Command, "command");

      --  Start with command
      Append (Buffer, Command);

      --  Add arguments with GS separator before each
      for Arg of Args loop
         declare
            Arg_Str : constant String := To_String (Arg);
         begin
            Validate_Input (Arg_Str, "argument");
            Append (Buffer, PROTOCOL_GS);
            Append (Buffer, Arg_Str);
         end;
      end loop;

      --  Add FS terminator (no trailing GS per BRL-CAD spec)
      Append (Buffer, PROTOCOL_FS);

      return To_String (Buffer);
   end Encode_Request;

   function Parse_Fields (Message : String) return Unbounded_String_Array is
      --  Count GS separators to determine field count (matches C implementation)
      Field_Count : Natural := 1;  -- At least one field (before first GS or FS)
      Parse_Len   : Natural := Message'Length;
   begin
      --  Remove trailing FS if present
      if Parse_Len > 0 and then Message (Message'Last) = PROTOCOL_FS then
         Parse_Len := Parse_Len - 1;
      end if;

      --  Count GS separators (field count = separator count + 1)
      for I in Message'First .. Message'First + Parse_Len - 1 loop
         if Message (I) = PROTOCOL_GS then
            Field_Count := Field_Count + 1;
         end if;
      end loop;

      --  Extract fields
      declare
         Fields      : Unbounded_String_Array (1 .. Field_Count);
         Field_Index : Positive := 1;
         Field_Start : Positive := Message'First;
      begin
         for I in Message'First .. Message'First + Parse_Len - 1 loop
            if Message (I) = PROTOCOL_GS then
               --  End of field - extract content before separator
               if I > Field_Start then
                  Fields (Field_Index) :=
                    To_Unbounded_String (Message (Field_Start .. I - 1));
               else
                  --  Empty field
                  Fields (Field_Index) := Null_Unbounded_String;
               end if;
               Field_Index := Field_Index + 1;
               Field_Start := I + 1;
            end if;
         end loop;

         --  Handle final field (after last GS or entire message if no GS)
         if Field_Index <= Field_Count then
            if Message'First + Parse_Len > Field_Start then
               Fields (Field_Index) := To_Unbounded_String
                 (Message (Field_Start .. Message'First + Parse_Len - 1));
            else
               --  Empty final field
               Fields (Field_Index) := Null_Unbounded_String;
            end if;
         end if;

         return Fields;
      end;
   end Parse_Fields;

   procedure Decode_Response
     (Buffer : String;
      Status : out Unbounded_String;
      Result : out Unbounded_String;
      Error  : out Unbounded_String)
   is
   begin
      --  Verify FS terminator present
      if Buffer'Length = 0
        or else Buffer (Buffer'Last) /= PROTOCOL_FS
      then
         Raise_Protocol_Error ("Decode", "Missing FS terminator");
      end if;

      --  Parse fields (BRL-CAD spec: status␝result␝error␜)
      declare
         Fields : constant Unbounded_String_Array := Parse_Fields (Buffer);
      begin
         --  Response must have exactly 3 fields per BRL-CAD spec
         if Fields'Length < 3 then
            Raise_Protocol_Error
              ("Decode", "Response must have 3 fields (status, result, error)");
         end if;

         --  Extract fields (no memory management needed with unbounded strings)
         Status := Fields (1);
         Result := Fields (2);
         Error  := Fields (3);
      end;
   end Decode_Response;

end MGED_Socket.Protocol;
