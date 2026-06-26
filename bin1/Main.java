import java.io.*;

class Main {
    public static void main(String[] args) throws Exception {
        try {
            // Configura a leitura para o arquivo físico de texto
            FileReader in = new FileReader("teste.txt");
            Scanner scanner = new Scanner(in);
            parser parser = new parser(scanner);
            
            // Executa o Analisador Sintático
            parser.parse();
            System.out.println("Arquivo sem erros de sintaxe!");
        } catch (FileNotFoundException e) {
            System.out.println("Erro: O arquivo 'teste.txt' nao foi encontrado na raiz da pasta.");
        } catch (Exception e) {
            System.out.println("Erro de sintaxe: " + e);
        }
    }
}