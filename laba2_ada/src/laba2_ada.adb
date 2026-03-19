with Ada.Text_IO; use Ada.Text_IO;
with Ada.Integer_Text_IO; use Ada.Integer_Text_IO;
with Ada.Real_Time; use Ada.Real_Time;
with Ada.Numerics.Discrete_Random;

procedure Laba2_Ada is

   COUNT : constant Integer := 1_000_000_000;
   type Int_Array is array (0 .. COUNT - 1) of Integer;
   type Int_Array_Access is access Int_Array;
   Arr : Int_Array_Access;

   subtype Value_Range is Integer range 1 .. 100;
   package Random_Value is new Ada.Numerics.Discrete_Random (Value_Range);
   G_Val : Random_Value.Generator;

   subtype Index_Range is Integer range 0 .. COUNT - 1;
   package Random_Index is new Ada.Numerics.Discrete_Random (Index_Range);
   G_Idx : Random_Index.Generator;

   Negative_Number : Integer;
   Random_Idx      : Integer;
   
   type Thread_Counts_Array is array (Positive range <>) of Integer;
   Thread_Counts : constant Thread_Counts_Array := (1, 2, 4, 6, 8, 10, 12);

   protected Monitor is
      procedure Reset (Expected : Integer);
      procedure Update_Min (Local_Min : Integer; Local_Min_Index : Integer);
      procedure Increment_Thread_Count;
      entry Wait_For_Completion;
      function Get_Min return Integer;
      function Get_Min_Index return Integer;
   private
      Global_Min       : Integer := Integer'Last; 
      Global_Min_Index : Integer := -1;
      Thread_Count     : Integer := 0;
      Expected_Threads : Integer := 0;
   end Monitor;

   protected body Monitor is
      procedure Reset (Expected : Integer) is
      begin
         Global_Min := Integer'Last;
         Global_Min_Index := -1;
         Thread_Count := 0;
         Expected_Threads := Expected;
      end Reset;

      procedure Update_Min (Local_Min : Integer; Local_Min_Index : Integer) is
      begin
         if Local_Min < Global_Min then
            Global_Min := Local_Min;
            Global_Min_Index := Local_Min_Index;
         end if;
      end Update_Min;

      procedure Increment_Thread_Count is
      begin
         Thread_Count := Thread_Count + 1;
      end Increment_Thread_Count;

      entry Wait_For_Completion when Thread_Count = Expected_Threads is
      begin
         null; 
      end Wait_For_Completion;

      function Get_Min return Integer is (Global_Min);
      function Get_Min_Index return Integer is (Global_Min_Index);
   end Monitor;

   task type Worker_Task is
      entry Start (Start_Index : Integer; Finish_Index : Integer);
   end Worker_Task;

   task body Worker_Task is
      Local_Min       : Integer := Integer'Last;
      Local_Min_Index : Integer := -1;
      S, F            : Integer;
   begin
      accept Start (Start_Index : Integer; Finish_Index : Integer) do
         S := Start_Index;
         F := Finish_Index;
      end Start;

      for I in S .. F - 1 loop
         if Arr (I) < Local_Min then
            Local_Min := Arr (I);
            Local_Min_Index := I;
         end if;
      end loop;

      Monitor.Update_Min (Local_Min, Local_Min_Index);
      Monitor.Increment_Thread_Count;
   end Worker_Task;

begin
   Arr := new Int_Array;

   Random_Value.Reset (G_Val);
   Random_Index.Reset (G_Idx);

   Put ("Enter a negative number to find (like -777): ");
   Get (Negative_Number);

   Put_Line ("");
   Put_Line ("Wait for the array to fill...");
   
   for I in 0 .. COUNT - 1 loop
      Arr (I) := Random_Value.Random (G_Val);
   end loop;

   Random_Idx := Random_Index.Random (G_Idx);
   Arr (Random_Idx) := Negative_Number;
   
   Put ("The array was generated. The index of the negative number is ");
   Put (Item => Random_Idx, Width => 1);
   Put_Line ("");

   Put_Line ("--------------------------------------------------");
   
   for Thread_Num of Thread_Counts loop
      declare
         Tasks : array (1 .. Thread_Num) of Worker_Task;
         Sub_Array_Count : constant Integer := COUNT / Thread_Num;
         Start_Time, End_Time : Time;
         Elapsed : Time_Span;
         Total_Ms : Long_Integer;
         S, F : Integer;
      begin
         Put_Line ("");
         Put ("Launching search with ");
         Put (Item => Thread_Num, Width => 1);
         Put_Line (" threads");

         Monitor.Reset (Thread_Num);
         Start_Time := Clock;

         for I in 0 .. Thread_Num - 1 loop
            S := I * Sub_Array_Count;
            if I = Thread_Num - 1 then
               F := COUNT;
            else
               F := S + Sub_Array_Count;
            end if;
            
            Tasks (I + 1).Start (S, F);
         end loop;

         Monitor.Wait_For_Completion;
         End_Time := Clock;

         Elapsed := End_Time - Start_Time;
         -- Перетворюємо Time_Span у мілісекунди коректно
         Total_Ms := Long_Integer (To_Duration (Elapsed) * 1000.0);

         Put ("Minimum element: ");
         Put (Item => Monitor.Get_Min, Width => 1);
         Put_Line ("");
         
         Put ("Index of minimum element: ");
         Put (Item => Monitor.Get_Min_Index, Width => 1);
         Put_Line ("");
         
         Put ("Executing time: ");
         Put (Item => Integer (Total_Ms / 1000), Width => 1);
         Put (" s, ");
         Put (Item => Integer (Total_Ms mod 1000), Width => 1);
         Put_Line (" ms");
      end;
   end loop;

   Put_Line ("The work has been finished.");
end Laba2_Ada;