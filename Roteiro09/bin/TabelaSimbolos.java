import java.util.*;

public class TabelaSimbolos {
    private static Stack<HashMap<String, String>> pilhas = new Stack<>();
    static { pilhas.push(new HashMap<>()); }

    public static void entrarEscopo() { pilhas.push(new HashMap<>()); }
    public static void sairEscopo() { if (pilhas.size() > 1) pilhas.pop(); }

    public static void declarar(String nome, String tipo) throws Exception {
        if (pilhas.peek().containsKey(nome)) throw new Exception("Erro: Variável '" + nome + "' duplicada!");
        pilhas.peek().put(nome, tipo);
    }

    public static void verificar(String nome) throws Exception {
        for (int i = pilhas.size() - 1; i >= 0; i--) {
            if (pilhas.get(i).containsKey(nome)) return;
        }
        throw new Exception("Erro: Variável '" + nome + "' não declarada!");
    }
}