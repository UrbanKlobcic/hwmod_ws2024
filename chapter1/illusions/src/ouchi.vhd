use work.vhdldraw_pkg.all;

/*
Authur: Urban Klobcic
This is supposed to be code for a optical illustion. 
It is not fully finished, since I am doing these tasks only to learn how to work with VHDL
and since finishing this task does not fulfill this objective I have left this task unfinished. 
Finishing this task would take maybe another 30 minutes to think through the problem of the middle square
and how to draw the other rac. Therefore, I am leaving this as it is currently. 

To run the code do the following commands:
make sim
ffplay ouchi.ppm
*/

entity ouchi is
end entity;

architecture arch of ouchi is
begin
	process is
		constant window_size : natural := 800;
		variable vhdldraw : vhdldraw_t;

		-- you might want to add some auxiliary subprograms or constants / variables in here
		constant horizontal_rac_x : integer := 32;
		constant horizontal_rac_y : integer := 8;
		constant vertical_rec_x : integer := 8;
		constant vertical_rec_y : integer := 32;
		
		type ractangle_r is record
			color : color_t;
			x, y : integer;
		end record;
		variable horizontal_rec : ractangle_r := (
			color => BLACK,
			x => horizontal_rac_x,
			y => horizontal_rac_y
		);
		variable vertical_rec : ractangle_r := (
			color => BLACK,
			x => vertical_rec_x,
			y => vertical_rec_y
		);
	begin
		vhdldraw.init(window_size);
		-- draw the illusion here
		for i in 0 to window_size/horizontal_rac_x loop
			for j in 0 to window_size/horizontal_rac_y loop
				if (i*horizontal_rec.x > 300 and i*horizontal_rec.x < 500) and (j*horizontal_rec.y > 288 and j*horizontal_rec.y < 512) then 
					if (i*horizontal_rac_x/3 mod 2 = 0) and (j*horizontal_rac_y*3 mod 2 = 0) then 
						vhdldraw.setColor(vertical_rec.color);  
						vhdldraw.fillRectangle(i*horizontal_rac_x, j*horizontal_rac_y, vertical_rec.x, vertical_rec.y);
					elsif (i mod 2 = 1) and (j mod 2 = 1) then 
						vhdldraw.setColor(vertical_rec.color);  
						vhdldraw.fillRectangle(i*horizontal_rac_x, j*horizontal_rac_y, vertical_rec.x, vertical_rec.y);
					end if;
				elsif (i mod 2 = 0) and (j mod 2 = 0) then 
					vhdldraw.setColor(horizontal_rec.color);  
					vhdldraw.fillRectangle(i*horizontal_rec.x, j*horizontal_rec.y, horizontal_rec.x, horizontal_rec.y);
				elsif (i mod 2 = 1) and (j mod 2 = 1) then 
					vhdldraw.setColor(horizontal_rec.color);  
					vhdldraw.fillRectangle(i*horizontal_rec.x, j*horizontal_rec.y, horizontal_rec.x, horizontal_rec.y);
				end if;
			end loop;
		end loop;
		
		vhdldraw.show("ouchi.ppm");
		wait;
	end process;

end architecture;
