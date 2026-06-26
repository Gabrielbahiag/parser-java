import java.util.HashMap;

public class TabelaSimbolos {
    // Armazena: nome da variável -> tipo (int/float)
    private static HashMap<String, String> simbolos = new HashMap<>();

    public static void declarar(String nome, String tipo) throws Exception {
        if (simbolos.containsKey(nome)) {
            throw new Exception("ERRO SEMANTICO: Variavel '" + nome + "' ja declarada!");
        }
        simbolos.put(nome, tipo);
        System.out.println("Semantica: Variavel '" + nome + "' do tipo " + tipo + " declarada.");
    }

    public static void verificar(String nome) throws Exception {
        if (!simbolos.containsKey(nome)) {
            throw new Exception("ERRO SEMANTICO: Variavel '" + nome + "' nao declarada!");
        }
    }
}