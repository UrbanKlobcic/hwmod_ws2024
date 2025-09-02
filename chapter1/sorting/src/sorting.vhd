library ieee;
use ieee.math_real.all;

use work.vhdldraw_pkg.all;
use work.math_pkg.all;

entity sorting is
end entity;

architecture arch of sorting is
	type int_arr_t is array(integer range<>) of integer;

	-- You can use this for debugging
	procedure print_array(int_arr : int_arr_t) is
	begin
		for i in int_arr'low to int_arr'high loop
			report to_string(int_arr(i));
		end loop;
	end procedure;

	-- Bottom-up iterative mergesort (stable, ascending)
	procedure mergesort(data : inout int_arr_t) is
		variable tmp   : int_arr_t(data'low to data'high);
		variable n     : natural := data'length;

		-- tiny helper
		function min_int(a, b : integer) return integer is
		begin
			if a < b then return a; else return b; end if;
		end function;

		variable curr_width : natural := 1;      -- current run curr_width
		variable left_indx  : integer;
		variable mid   : integer;
		variable right_indx : integer;
		variable i, j, k : integer;
	begin
		if n <= 1 then
			return;
		end if;

		-- Merge runs of size curr_width, doubling each pass
		while curr_width < n loop
			left_indx := data'low;

			-- Merge adjacent pairs: [left_indx..mid] with [mid+1..right_indx]
			while left_indx <= data'high loop
				mid := left_indx + integer(curr_width) - 1;
				if mid >= data'high then
					exit;  -- no right_indx half left_indx to merge on this pass
				end if;

				right_indx := min_int(left_indx + integer(2*curr_width) - 1, data'high);

				-- merge to tmp
				i := left_indx;
				j := mid + 1;
				k := left_indx;
				while (i <= mid) and (j <= right_indx) loop
					if data(i) <= data(j) then
						tmp(k) := data(i);
						i := i + 1;
					else
						tmp(k) := data(j);
						j := j + 1;
					end if;
					k := k + 1;
				end loop;

				while (i <= mid) loop
					tmp(k) := data(i);
					i := i + 1;
					k := k + 1;
				end loop;

				while (j <= right_indx) loop
					tmp(k) := data(j);
					j := j + 1;
					k := k + 1;
				end loop;

				-- copy merged block back
				for idx in left_indx to right_indx loop
					data(idx) := tmp(idx);
				end loop;

				left_indx := right_indx + 1;  -- next pair
			end loop;

			curr_width := curr_width * 2;
		end loop;
	end procedure;

	procedure my_mergesort(data : inout int_arr_t) is
		variable temp : int_arr_t(0 to data'length);
		variable data_length : integer := data'length;
		variable mid : integer := data'length/2;
	begin
	 -- add your implementaion here. Note that you can add further subprograms as you please and we recommend you to do so
		report "mid = " & to_string(mid);
		if data_length = 1 then
			return;
		else 
			
		end if;
	end procedure;

	procedure quicksort(data : inout int_arr_t) is
	begin
	 -- add your implementaion here. Note that you can add further subprograms as you please and we recommend you to do so
	end procedure;
	
	procedure sort(data : inout int_arr_t) is
	begin
		-- uncomment the one you implemented
		mergesort(data);
		-- quicksort(data);
	end procedure;

	procedure draw_array(arr : int_arr_t; nr : inout integer) is
		variable draw     : vhdldraw_t;
		constant W       : natural := 400;
		constant H       : natural := 300;
		variable base_y  : integer := integer(H) / 2;           -- zero line
		variable bar_w   : natural := W / arr'length;           -- at least 1 px
		variable max_abs : natural := 0;

		variable i   : integer;
		variable v   : integer;
		variable av  : natural;
		variable hpx : natural;
		variable x,y : integer;
	begin
		if bar_w = 0 then bar_w := 1; end if;

		-- find max |value| for scaling
		for i in arr'range loop
			if arr(i) < 0 then av := natural(-arr(i)); else av := natural(arr(i)); end if;
			if av > max_abs then max_abs := av; end if;
		end loop;
		if max_abs = 0 then max_abs := 1; end if;

		-- canvas + midline
		draw.init(W, H);
		draw.clear(WHITE);
		draw.setColor(BLACK);
		draw.drawLine(0, base_y, integer(W) - 1, base_y);

		-- draw bars
		for i in arr'low to arr'high loop
			v := arr(i);
			if v < 0 then av := natural(-v); draw.setColor(BLUE);
			else           av := natural( v); draw.setColor(RED);
			end if;

			-- scale height to half the frame
			hpx := (av * natural(base_y - 1)) / max_abs;
			if (hpx = 0) and (av > 0) then hpx := 1; end if;  -- make tiny values visible

			x := (i - arr'low) * integer(bar_w);

			if v >= 0 then                      -- bar upwards
				y := base_y - integer(hpx);
				draw.fillRectangle(x, y, integer(bar_w), integer(hpx));
			else                                -- bar downwards
				y := base_y;
				draw.fillRectangle(x, y, integer(bar_w), integer(hpx));
			end if;
		end loop;

		-- export and bump counter
		draw.show("sorted" & to_string(nr) & ".ppm");
		nr := nr + 1;
	end procedure;

begin

	main : process is
		variable arr0 : int_arr_t(-10 downto -19) := (10, 9, 8, 7, 6, 5, 4, 3, 2, 1);
		variable arr1 : int_arr_t(-5 to 5) := (-12, 45, 78, -23, 56, 89, 34, 67, 91, -15, -42);
		variable arr2 : int_arr_t(5 downto 0) := (-10, -11, -12, -13, -17, -22);
		variable arr3 : int_arr_t(0 to 12) := (10,10,20,-1,2,5,2,6,-50,40,3,5,-21);
		variable cnt : natural := 0;
	begin
		sort(arr0);
		print_array(arr0);
		report "###";
		draw_array(arr0, cnt);

		sort(arr3);
		print_array(arr3);
		report "###";
		draw_array(arr3, cnt);

		sort(arr2);
		print_array(arr2);
		report "###";
		draw_array(arr2, cnt);

		wait;
	end process;
end architecture;

