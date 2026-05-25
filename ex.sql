GO
-- Criando uma trigger que é aplicada quando o INSERT aparece na teaches
CREATE OR ALTER TRIGGER dbo.trigger_prevent_assignment_teaches
ON dbo.teaches           
AFTER INSERT            
AS
BEGIN
    -- if exists para verificar se o professor ja tem 2 ou mais aulas no ano
    IF EXISTS (
        SELECT t.ID
        FROM dbo.teaches t
        -- usa a tabela temporaria INSERTED que armazena os dados da aula nova
        -- inner join junta o professor e o ano que esta sendo inserido
        INNER JOIN INSERTED ON t.ID = INSERTED.ID AND t.year = INSERTED.year
        -- vai agrupar por id de professor e ano
        GROUP BY t.ID, t.year
        -- se o contador for maior que 2, o trigger vai ser acionado
        HAVING COUNT(*) > 2 
    )
    BEGIN
        -- mensagem que vai aparecer caso o trigger seja acionado
        RAISERROR ('O instrutor possui 2 ou mais atribuições neste ano', 16, 1);
        -- funciona como um ctrl + z que vai cancelar o insert invalidado pelo trigger
        ROLLBACK TRANSACTION;
    END
END;
GO

--testes com o instrutor 22591 no ano de 2007:
SELECT * FROM dbo.teaches WHERE ID = '22591' AND year = 2007;

-- insert para tentar colocar mais uma aula no mesmo ano para forçar o erro
INSERT INTO dbo.teaches (ID, course_id, sec_id, semester, year)
VALUES ('22591', '169', '1', 'Spring', 2007);

