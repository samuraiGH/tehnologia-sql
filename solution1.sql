-- объекты у которых последний хозяин умер не раньше чем
-- 5 месяцев назад
WITH orphan_object AS (
	SELECT object.id_object, max(agent.death_date) AS last_death_date
	FROM object
	LEFT JOIN personal_doc_property 
		ON object.id_object = personal_doc_property.id_object
	LEFT JOIN agent
		ON personal_doc_property.id_agent = agent.id_agent
	GROUP BY object.id_object
	HAVING
		count(*) = count(agent.death_date)
		and (CURRENT_DATE - INTERVAL '5 month' ) >= max(agent.death_date)
)

SELECT orphan_object.id_object FROM orphan_object
LEFT JOIN residence ON orphan_object.id_object = residence.id_object
LEFT JOIN agent ON residence.id_agent = agent.id_agent
GROUP BY orphan_object.id_object
HAVING count(*) = count(*) FILTER(
	WHERE
		residence.id_residence_type <> 1
		OR residence.end_date <= orphan_object.last_death_date
		OR agent.death_date <= orphan_object.last_death_date
)