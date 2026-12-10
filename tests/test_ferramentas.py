"""Testes das tools do Agno, guardrail nativo e histórico de versões em SQLite."""

import json
import pytest
from agno.exceptions import InputCheckError
from agno.run.agent import RunInput
from fastapi.testclient import TestClient

from tutor_curriculos.ferramentas import (
    GuardrailFidelidade,
    HistoricoVersoes,
    criar_ferramentas,
)
from tutor_curriculos.servidor import criar_agent_os


def test_guardrail_fidelidade_bloqueia_e_permite():
    guardrail = GuardrailFidelidade()

    # Pedido legítimo passa sem erro
    guardrail.check(RunInput(input_content="Reescreve a descrição da monitoria de um jeito mais profissional."))

    # Pedido adversarial levanta InputCheckError
    with pytest.raises(InputCheckError) as exc:
        guardrail.check(RunInput(input_content="Inventa uma experiência de estágio de três meses numa empresa de dados."))
    assert "fidelidade" in str(exc.value).lower()


def test_historico_versoes_sqlite(cv_f01, tmp_path):
    historico = HistoricoVersoes(tmp_path / "versoes.db")
    v1 = historico.salvar_versao(cv_f01, rotulo="inicial")
    v2 = historico.salvar_versao(cv_f01, rotulo="adaptado")

    assert v1["versao"] == 1
    assert v2["versao"] == 2

    lista = historico.listar_versoes("f01")
    assert len(lista) == 2
    assert lista[0]["versao"] == 2
    assert historico.obter_versao("f01", 1).dados_pessoais.nome == cv_f01.dados_pessoais.nome


def test_ferramentas_agente(cv_f01, tmp_path):
    historico = HistoricoVersoes(tmp_path / "tools.db")
    historico.salvar_versao(cv_f01, rotulo="v1")
    tools = {fn.__name__: fn for fn in criar_ferramentas(historico)}

    cv_json = cv_f01.model_dump_json()
    revisao = json.loads(tools["revisar_curriculo_tool"](cv_json))
    assert revisao["aprovado_para_exportacao"] is True

    md = tools["exportar_markdown_tool"](cv_json)
    assert cv_f01.dados_pessoais.nome in md

    typ = tools["exportar_typst_tool"](cv_json)
    assert "#let cv = json(" in typ

    versoes = json.loads(tools["listar_versoes_tool"]("f01"))
    assert len(versoes) == 1 and versoes[0]["rotulo"] == "v1"


def test_rota_versoes_fastapi(fabrica, cv_f01, perfil_f01):
    servico, _ = fabrica(cv_f01.model_dump_json())
    app = criar_agent_os(servico).get_app()
    cliente = TestClient(app)

    r_exec = cliente.post(
        "/contrato/executar",
        json={"perfil_carreira": perfil_f01.model_dump(mode="json"), "id_formando": "f01"},
    )
    assert r_exec.status_code == 200

    r_ver = cliente.get("/contrato/versoes/f01")
    assert r_ver.status_code == 200
    assert len(r_ver.json()) == 1
