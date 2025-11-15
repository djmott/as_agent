#include <fstream>
#include <gflags/gflags.h>
#include <iostream>
#include <llama.h>
#include <string>
#include <vector>

// Command-line flag definitions
DEFINE_bool(chat, false, "Enable chat interface mode");
DEFINE_string(model, "", "Path to LLM model file (required for chat mode)");

// Forward declarations
bool validateFlags();
void runChatInterface();
bool initializeLlama(const std::string &modelPath, llama_model *&model,
                     llama_context *&ctx);
void cleanupLlama(llama_model *model, llama_context *ctx);
std::string getLlamaResponse(llama_context *ctx, const std::string &prompt);

int main(int argc, char *argv[]) {
  // Parse command-line flags
  gflags::ParseCommandLineFlags(&argc, &argv, true);

  // Validate flags
  if (!validateFlags()) {
    return 1;
  }

  // Route to appropriate mode
  if (FLAGS_chat) {
    runChatInterface();
  } else {
    std::cout << "No operation mode specified. Use --chat to enter chat mode."
              << std::endl;
    std::cout << "Use --help to see available flags." << std::endl;
  }

  return 0;
}

bool validateFlags() {
  // If chat mode is enabled, model path must be provided
  if (FLAGS_chat && FLAGS_model.empty()) {
    std::cerr << "Error: --model flag is required when --chat is enabled."
              << std::endl;
    std::cerr << "Usage: " << gflags::ProgramInvocationShortName()
              << " --chat --model=<path_to_model>" << std::endl;
    return false;
  }

  // If model is specified, validate file exists
  if (!FLAGS_model.empty()) {
    std::ifstream file(FLAGS_model);
    if (!file.good()) {
      std::cerr << "Error: Model file '" << FLAGS_model
                << "' does not exist or is not readable." << std::endl;
      return false;
    }
    file.close();
  }

  return true;
}

void runChatInterface() {
  std::cout << "Entering chat mode..." << std::endl;

  llama_model *model = nullptr;
  llama_context *ctx = nullptr;

  // Initialize llama-cpp
  if (!initializeLlama(FLAGS_model, model, ctx)) {
    std::cerr << "Failed to initialize llama-cpp. Exiting." << std::endl;
    return;
  }

  std::cout
      << "Chat interface ready. Type 'exit' or 'quit' to exit, or press Ctrl+D."
      << std::endl;
  std::cout << "> ";

  std::string userInput;
  while (std::getline(std::cin, userInput)) {
    // Check for exit commands
    if (userInput == "exit" || userInput == "quit") {
      break;
    }

    // Skip empty input
    if (userInput.empty()) {
      std::cout << "> ";
      continue;
    }

    // Get response from LLM
    try {
      std::string response = getLlamaResponse(ctx, userInput);
      std::cout << response << std::endl;
    } catch (const std::exception &e) {
      std::cerr << "Error generating response: " << e.what() << std::endl;
    }

    std::cout << "> ";
  }

  // Cleanup
  cleanupLlama(model, ctx);
  std::cout << "\nExiting chat mode." << std::endl;
}

bool initializeLlama(const std::string &modelPath, llama_model *&model,
                     llama_context *&ctx) {
  try {
    // Initialize llama backend
    llama_backend_init();

    // Load model
    llama_model_params modelParams = llama_model_default_params();
    model = llama_model_load_from_file(modelPath.c_str(), modelParams);

    if (model == nullptr) {
      std::cerr << "Error: Failed to load model from '" << modelPath << "'"
                << std::endl;
      llama_backend_free();
      return false;
    }

    // Create context
    llama_context_params ctxParams = llama_context_default_params();
    ctx = llama_init_from_model(model, ctxParams);

    if (ctx == nullptr) {
      std::cerr << "Error: Failed to create llama context" << std::endl;
      llama_model_free(model);
      llama_backend_free();
      return false;
    }

    return true;
  } catch (const std::exception &e) {
    std::cerr << "Exception during llama initialization: " << e.what()
              << std::endl;
    if (model != nullptr) {
      llama_model_free(model);
    }
    llama_backend_free();
    return false;
  }
}

void cleanupLlama(llama_model *model, llama_context *ctx) {
  if (ctx != nullptr) {
    llama_free(ctx);
  }
  if (model != nullptr) {
    llama_model_free(model);
  }
  llama_backend_free();
}

std::string getLlamaResponse(llama_context *ctx, const std::string &prompt) {
  // Get vocab from model
  const llama_model *model = llama_get_model(ctx);
  const llama_vocab *vocab = llama_model_get_vocab(model);

  // Tokenize the prompt
  std::vector<llama_token> tokens;
  tokens.resize(prompt.length() + 1);

  int32_t n_tokens = llama_tokenize(vocab, prompt.c_str(), prompt.length(),
                                    tokens.data(), tokens.size(), true, false);
  if (n_tokens < 0) {
    tokens.resize(-n_tokens);
    n_tokens = llama_tokenize(vocab, prompt.c_str(), prompt.length(),
                              tokens.data(), tokens.size(), true, false);
  }

  if (n_tokens < 0) {
    throw std::runtime_error("Failed to tokenize input");
  }

  tokens.resize(n_tokens);

  // Create batch for initial prompt
  llama_batch batch = llama_batch_get_one(tokens.data(), n_tokens);
  // Set logits for the last token so we can sample from it
  batch.logits[batch.n_tokens - 1] = 1;

  // Evaluate the tokens
  int32_t decode_result = llama_decode(ctx, batch);
  if (decode_result < 0) {
    throw std::runtime_error("Failed to decode tokens");
  }

  // Create a simple sampler (greedy)
  llama_sampler *sampler = llama_sampler_init_greedy();

  // Generate response token by token (simplified - generate up to 100 tokens)
  std::string response;
  const int max_tokens = 100;
  int tokens_generated = 0;

  while (tokens_generated < max_tokens) {
    // Sample next token
    llama_token newTokenId = llama_sampler_sample(sampler, ctx, -1);

    // Check for EOS token
    if (llama_vocab_is_eog(vocab, newTokenId)) {
      break;
    }

    // Convert token to string
    char tokenStr[32];
    int32_t nChars = llama_token_to_piece(vocab, newTokenId, tokenStr,
                                          sizeof(tokenStr), 0, false);

    if (nChars > 0) {
      response += std::string(tokenStr, nChars);
    }

    // Accept the token (updates sampler state)
    llama_sampler_accept(sampler, newTokenId);

    // Add token to batch for next decode
    batch = llama_batch_get_one(&newTokenId, 1);
    batch.logits[0] = 1; // Request logits for the next token
    decode_result = llama_decode(ctx, batch);

    if (decode_result < 0) {
      break;
    }

    tokens_generated++;
  }

  // Cleanup sampler
  llama_sampler_free(sampler);

  if (response.empty()) {
    response = "[No response generated]";
  }

  return response;
}
