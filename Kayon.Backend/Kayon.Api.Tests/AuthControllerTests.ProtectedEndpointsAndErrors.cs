using Kayon.Api.Controllers;
using Kayon.Api.DTOs;
using Kayon.Api.Services;
using Microsoft.AspNetCore.Mvc;
using Moq;
using Xunit;
using System.Threading.Tasks;
using Microsoft.Extensions.Options;
using Kayon.Api.Configurations;
using Microsoft.Extensions.Logging;
using Kayon.Api.Models;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Configuration;

namespace Kayon.Api.Tests
{
    public class AuthControllerProtectedEndpointsAndErrorsTests
    {
        private readonly Mock<IUserService> _userServiceMock;
        private readonly Mock<IUserAgencyService> _userAgencyServiceMock;
        private readonly Mock<IOptions<JwtSettings>> _jwtSettingsMock;
        private readonly Mock<ILogger<AuthController>> _loggerMock;
        private readonly Mock<IAltchaService> _altchaServiceMock;
        private readonly IMemoryCache _cache;
        private readonly Mock<IConfiguration> _configurationMock;
        private readonly AuthController _controller;

        public AuthControllerProtectedEndpointsAndErrorsTests()
        {
            _userServiceMock = new Mock<IUserService>();
            _userAgencyServiceMock = new Mock<IUserAgencyService>();
            _jwtSettingsMock = new Mock<IOptions<JwtSettings>>();
            _jwtSettingsMock.Setup(x => x.Value).Returns(new JwtSettings
            {
                SecretKey = "ThisIsAVerySecureSecretKeyForTestingPurposesOnly123456789",
                Issuer = "KayonAPI",
                Audience = "KayonMobile",
                ExpirationInMinutes = 60,
                RefreshTokenExpirationInDays = 7
            });
            _loggerMock = new Mock<ILogger<AuthController>>();
            _altchaServiceMock = new Mock<IAltchaService>();
            _cache = new MemoryCache(new MemoryCacheOptions());
            _configurationMock = new Mock<IConfiguration>();
            _controller = new AuthController(
                _userServiceMock.Object,
                _userAgencyServiceMock.Object,
                _jwtSettingsMock.Object,
                _loggerMock.Object,
                _altchaServiceMock.Object,
                _cache,
                _configurationMock.Object);
        }

        // Les méthodes GetCurrentUser et gestion des claims doivent être adaptées selon la logique réelle du contrôleur
        [Fact]
        public async Task Login_WithMalformedRequest_ReturnsBadRequest()
        {
            var request = new LoginRequestDto { Email = null, Password = null };
            // Simule une validation côté contrôleur
            _controller.ModelState.AddModelError("Email", "Required");

            var result = await _controller.Login(request);

            var actionResult = Assert.IsType<ActionResult<ApiResponseDto<LoginResponseDto>>>(result);
            var badRequest = Assert.IsType<BadRequestObjectResult>(actionResult.Result);
        }

        [Fact]
        public async Task Login_WhenServiceThrowsException_ReturnsStatusCode500()
        {
            var request = new LoginRequestDto { Email = "test@example.com", Password = "password", AltchaPayload = "ok" };
            _altchaServiceMock.Setup(s => s.ValidatePayloadAsync(request.AltchaPayload!))
                .ReturnsAsync(true);
            _userServiceMock.Setup(s => s.ValidateCredentialsAsync(request.Email, request.Password)).ThrowsAsync(new System.Exception("DB error"));

            var result = await _controller.Login(request);

            var actionResult = Assert.IsType<ActionResult<ApiResponseDto<LoginResponseDto>>>(result);
            var statusCodeResult = Assert.IsType<ObjectResult>(actionResult.Result);
            Assert.Equal(500, statusCodeResult.StatusCode);
        }
    }
}
