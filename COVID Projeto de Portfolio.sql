SELECT * FROM PortfolioProject..CovidDeaths
ORDER BY 1, 2

SELECT * FROM PortfolioProject..CovidVaccinations
ORDER BY 1, 2;

-- Procurando por Total de mortes vs Total de casos --
-- Aqui vemos a probabilidade de morrer contraindo covid no Brasil entre os fevereiro de 2020 e abril de 2021 --

SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases) * 100 as death_percentage
FROM PortfolioProject..CovidDeaths
WHERE location = 'Brazil'
ORDER BY 1, 2;


-- Procurando por Total de casos vs População --
-- Isso nos mostra a porcentagem da população que contraiu Covid  --
SELECT location, date, total_cases, population, (total_cases/population) * 100 as contract_percentage
FROM PortfolioProject..CovidDeaths
WHERE location = 'Brazil'
ORDER BY 1,2

-- Procurando por países com maior taxa de infecção com relação ao tamanho das suas populações --

SELECT location, MAX(total_cases) as highest_count, population, MAX((total_cases/population)) * 100 as PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
GROUP BY location, population
ORDER BY PercentPopulationInfected DESC;

-- Mostrando populações com a maior contagem de mortes --

SELECT location, MAX(total_deaths) as TotalDeathCount
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY TotalDeathCount DESC;

-- Ranqueando os continentes com base em seu total de mortes --

SELECT continent, MAX(total_deaths) as TotalDeathCount
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC;

-- Observando números globais --

SELECT date, SUM(new_cases) as total_cases, SUM(new_deaths) as total_deaths, SUM(new_cases)/SUM(new_deaths)*100 as death_percentage
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
GROUP BY date
ORDER BY 1, 2;

-- Dados gerais ao longo do mundo sobre casos, mortes e risco de morte --

SELECT SUM(new_cases) as total_cases, SUM(new_deaths) as total_deaths, SUM(new_deaths)/SUM(new_cases)*100 
as death_percentage
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
ORDER BY 1, 2;


SELECT * FROM PortfolioProject..CovidDeaths Dea
JOIN PortfolioProject..CovidVaccinations vac
ON dea.location = vac.location
AND dea.date = vac.date;

-- Observando Populações vs Porcentagem de pessoas vacinadas por país --

SELECT dea.location, MAX(dea.population) as total_population, MAX(vac.people_vaccinated) as people_vaccinated_total,
MAX(vac.people_vaccinated) / MAX(dea.population) * 100 as vaccination_percentage

FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac

ON dea.location = vac.location
AND dea.date = vac.date

WHERE dea.continent IS NOT NULL
GROUP BY dea.location
ORDER BY vaccination_percentage DESC;

-- Observando Populações totais vs Vacinações ao longo do tempo usando CTE --

With PopsVac (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
as
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(vac.new_vaccinations)
OVER(Partition by dea.location ORDER BY dea.location, dea.date) as RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
ON dea.location = vac.location AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
)

SELECT *, (RollingPeopleVaccinated/Population)*100
FROM PopsVac


-- Tabela temporária --

DROP TABLE IF EXISTS PercentPopulationVaccinated
CREATE TABLE PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)

INSERT INTO PercentPopulationVaccinated
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(vac.new_vaccinations)
OVER(Partition by dea.location ORDER BY dea.location, dea.date) as RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
ON dea.location = vac.location AND dea.date = vac.date
WHERE dea.continent IS NOT NULL

SELECT *, (RollingPeopleVaccinated/Population)*100
FROM PercentPopulationVaccinated


-- Criando visualização pra armazenar dados pra visualizações posteriores --

CREATE VIEW PercentPeopleVaccinated as 
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(vac.new_vaccinations)
OVER(Partition by dea.location ORDER BY dea.location, dea.date) as RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
ON dea.location = vac.location AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;