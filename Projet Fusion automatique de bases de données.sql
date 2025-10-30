-- premiere version 
create or replace function projet_BDA() returns void as $$
declare
	curs RECORD;
	tab_col text[];
	requette text;
	col1 text;
	col2 text;
	quir RECORD;
	DynCur REFCURSOR; 
	resultat_nom text;
	resultat_prix real;
	id INT := 0;
begin
	tab_col := ARRAY[]::text[];
	DROP TABLE IF exists c_all;
	CREATE TABLE c_all(pid INT, pname TEXT, pprice REAL);
	FOR curs IN SELECT * FROM public.meta LOOP
		SELECT array_agg(column_name ORDER BY 
  		CASE 
    		WHEN column_name ILIKE '%name%' THEN 1
    		WHEN column_name ILIKE '%price%' THEN 2
  		END)
		INTO tab_col
		FROM information_schema.columns
		WHERE table_name = lower(curs.table_name)
  		AND (column_name ILIKE '%name%' OR column_name ILIKE '%price%');

		requette := format('select %I AS col1,%I AS col2 from %I',tab_col [1],tab_col [2],lower(curs.table_name));
		OPEN DynCur FOR EXECUTE requette;
		FETCH DynCur INTO quir;
		WHILE FOUND LOOP
			id := id + 1;
			case curs.trans_code
				when 'CAP' then
					resultat_nom := UPPER(quir.col1);
					resultat_prix := quir.col2;
				when 'CAP+CUR' then
					resultat_nom := UPPER(quir.col1);
					resultat_prix := quir.col2/1.05;
				else
					resultat_nom := quir.col1;
					resultat_prix := quir.col2;
			end case;
			INSERT INTO public.c_all VALUES (id,resultat_nom,resultat_prix);
			FETCH DynCur INTO quir;
		END LOOP;
		CLOSE DynCur;
	END LOOP;
	
end
$$ language plpgsql;

select projet_BDA();

select *
from public.c_all

-- 2eme versio plus optimisée
create or replace function projet_BDA() returns void as $$
declare
	curs RECORD;
	tab_col text[];
	requette text;
	col1 text;
	col2 text;
	quir RECORD;
	DynCur REFCURSOR; 
	id INT := 0;
	resultat_nom text;
	resultat_nombre real;
begin
	tab_col := ARRAY[]::text[];
	DROP TABLE IF exists c_all;
	CREATE TABLE c_all(pid INT, pname TEXT, pprice REAL);
	FOR curs IN SELECT * FROM public.meta LOOP
		SELECT array_agg(column_name ORDER BY 
  		CASE 
    		WHEN column_name ILIKE '%name%' THEN 1
    		WHEN column_name ILIKE '%price%' THEN 2
  		END)
		INTO tab_col
		FROM information_schema.columns
		WHERE table_name = lower(curs.table_name)
  		AND (column_name ILIKE '%name%' OR column_name ILIKE '%price%');
		CASE curs.trans_code
			when 'CAP' then
				requette := format('select UPPER(%I) ::text AS col1,(%I)::real AS col2 from %I',tab_col [1],tab_col [2],lower(curs.table_name));
			when 'CAP+CUR' then
				requette := format('select UPPER(%I) ::text AS col1,((%I)/1.05)::real AS col2 from %I',tab_col [1],tab_col [2],lower(curs.table_name));
			else
				requette := format('select %I ::text AS col1,(%I)::real AS col2 from %I',tab_col [1],tab_col [2],lower(curs.table_name));
		END CASE;
		OPEN DynCur FOR EXECUTE requette;
		FETCH DynCur INTO quir;
		WHILE FOUND LOOP
			id := id + 1;
			resultat_nom := quir.col1;
			resultat_nombre := quir.col2;
			INSERT INTO public.c_all VALUES (id,resultat_nom,resultat_nombre);
			FETCH DynCur INTO quir;
		END LOOP;
		CLOSE DynCur;
	END LOOP;
	
end
$$ language plpgsql;

select projet_BDA();

select *
from public.c_all
